# frozen_string_literal: true

require "date"
require "jekyll"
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

  def published_in_build?(post, build_dir)
    return true if build_dir.to_s.empty?

    relative_path = URI.parse(post.url).path.sub(%r{\A/}, "")
    File.file?(File.join(build_dir, relative_path, "index.html"))
  end

  def draft_markdown(post)
    <<~MARKDOWN
      # LinkedIn draft: #{post.title}

      **Source:** #{post.url}

      ## Post

      #{post.text}
    MARKDOWN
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
