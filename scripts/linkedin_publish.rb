# frozen_string_literal: true

require "date"
require "jekyll"
require "json"
require "net/http"
require "uri"
require "yaml"

module LinkedInPublisher
  MAX_COMMENTARY_LENGTH = 3_000

  Post = Struct.new(:path, :title, :text, :url, keyword_init: true)

  module_function

  def parse_post(path, site_url:)
    source = File.read(path)
    front_matter, body = split_front_matter(source)
    metadata = YAML.safe_load(
      front_matter,
      permitted_classes: [Date, Time],
      aliases: true
    ) || {}

    linkedin = metadata["linkedin"]
    return nil if linkedin == false || linkedin.is_a?(Hash) && linkedin["enabled"] == false

    slug = Jekyll::Utils.slugify(File.basename(path, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, ""))
    url = "#{site_url.sub(%r{/\z}, "")}/posts/#{slug}/"
    title = metadata.fetch("title").to_s
    custom_text = linkedin["text"] if linkedin.is_a?(Hash)
    custom_text ||= metadata["linkedin_text"]
    summary = metadata["description"] || metadata["excerpt"] || first_paragraph(body)
    text = custom_text || [title, summary, url].compact.reject(&:empty?).join("\n\n")
    text = text.gsub("{{url}}", url).gsub("{{title}}", title)

    Post.new(path:, title:, text: truncate(text, url), url:)
  end

  def build_payload(post, author:)
    {
      author:,
      commentary: post.text,
      visibility: "PUBLIC",
      distribution: {
        feedDistribution: "MAIN_FEED",
        targetEntities: [],
        thirdPartyDistributionChannels: []
      },
      lifecycleState: "PUBLISHED",
      isReshareDisabledByAuthor: false
    }
  end

  def published_in_build?(post, build_dir)
    return true if build_dir.to_s.empty?

    relative_path = URI.parse(post.url).path.sub(%r{\A/}, "")
    File.file?(File.join(build_dir, relative_path, "index.html"))
  end

  def publish(post, author:, access_token:, api_version:, endpoint: "https://api.linkedin.com/rest/posts")
    uri = URI(endpoint)
    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{access_token}"
    request["Content-Type"] = "application/json"
    request["Linkedin-Version"] = api_version
    request["X-Restli-Protocol-Version"] = "2.0.0"
    request.body = JSON.generate(build_payload(post, author:))

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
      http.request(request)
    end
    return response if response.is_a?(Net::HTTPSuccess)

    raise "LinkedIn API returned HTTP #{response.code}: #{response.body}"
  end

  def split_front_matter(source)
    match = source.match(/\A---\s*\n(.*?)\n---\s*\n/m)
    raise "Post does not contain YAML front matter" unless match

    [match[1], source[match.end(0)..]]
  end

  def first_paragraph(body)
    body
      .split(/\n\s*\n/)
      .map { |paragraph| paragraph.gsub(/[#*_>`]/, "").strip }
      .reject(&:empty?)
      .first
  end

  def truncate(text, url)
    return text if text.length <= MAX_COMMENTARY_LENGTH

    "#{text[0, MAX_COMMENTARY_LENGTH - url.length - 5].rstrip}...\n\n#{url}"
  end

  def require_env(name)
    value = ENV[name].to_s
    raise "Missing required environment variable #{name}" if value.empty?

    value
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    raise "At least one post path is required" if ARGV.empty?

    site_url = LinkedInPublisher.require_env("SITE_URL")
    author = LinkedInPublisher.require_env("LINKEDIN_AUTHOR_URN")
    access_token = LinkedInPublisher.require_env("LINKEDIN_ACCESS_TOKEN")
    api_version = LinkedInPublisher.require_env("LINKEDIN_VERSION")
    site_build_dir = ENV["SITE_BUILD_DIR"]

    ARGV.each do |path|
      post = LinkedInPublisher.parse_post(path, site_url:)
      if post.nil?
        puts "Skipping #{path}: LinkedIn publishing is disabled"
        next
      end
      unless LinkedInPublisher.published_in_build?(post, site_build_dir)
        puts "Skipping #{path}: post is not present in the production Jekyll build"
        next
      end

      LinkedInPublisher.publish(post, author:, access_token:, api_version:)
      puts "Published #{path} to LinkedIn: #{post.url}"
    end
  rescue StandardError => e
    warn "LinkedIn publishing failed: #{e.message}"
    exit 1
  end
end
