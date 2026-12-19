# frozen_string_literal: true

require "date"
require "fileutils"
require "jekyll"
require "optparse"
require "yaml"
require_relative "linkedin_post"

# Builds copy-and-paste drafts for Reddit, dev.to, Hashnode, Bluesky, Mastodon
# and Hacker News from a post's front matter. Nothing is published.
module SocialDrafts
  PLATFORMS = %w[reddit devto hashnode bluesky mastodon hackernews].freeze
  LIMITS = { "bluesky" => 300, "mastodon" => 500, "hackernews" => 80, "reddit" => 300 }.freeze
  DEFAULTS_PATH = File.expand_path("../_data/social.yml", __dir__)

  Post = Struct.new(:path, :title, :summary, :url, :image, :categories, :tags, :body, :social, keyword_init: true)

  module_function

  def load_defaults(path = DEFAULTS_PATH)
    File.exist?(path) ? (YAML.safe_load_file(path) || {}) : {}
  end

  def parse_post(path, site_url:, defaults: load_defaults)
    front_matter, body = LinkedInPublisher.split_front_matter(File.read(path))
    meta = YAML.safe_load(front_matter, permitted_classes: [Date, Time], aliases: true) || {}
    social = meta["social"]
    return nil if social == false || social.is_a?(Hash) && social["enabled"] == false

    categories = Array(meta["categories"]).map(&:to_s)
    return nil if (categories & Array(defaults["exclude_categories"])).any?

    social = {} unless social.is_a?(Hash)
    slug = Jekyll::Utils.slugify(File.basename(path, ".md").sub(/\A\d{4}-\d{2}-\d{2}-/, ""))
    base = site_url.sub(%r{/\z}, "")
    image = meta["image"]
    image = image["path"] if image.is_a?(Hash)

    Post.new(
      path:,
      title: meta.fetch("title").to_s,
      summary: (social["summary"] || meta["description"] || LinkedInPublisher.first_paragraph(body)).to_s.strip,
      url: "#{base}/posts/#{slug}/",
      image: image && "#{base}/#{image.to_s.sub(%r{\A/}, '')}",
      categories:,
      tags: Array(meta["tags"]).map(&:to_s),
      body:,
      social:
    )
  end

  def hashtags(post)
    tags = Array(post.social["hashtags"] || post.tags)
    tags.map { |tag| tag.gsub(/[^[:alnum:]]/, "") }.reject(&:empty?).uniq.first(4).map { |tag| "##{tag}" }
  end

  def fit(text, limit)
    text.length <= limit ? text : "#{text[0, limit - 3].rstrip}..."
  end

  # Reserves room for a trailing URL so truncation never cuts the link.
  def short_text(post, limit, override)
    return override.gsub("{{url}}", post.url).gsub("{{title}}", post.title) if override

    tail = [hashtags(post).join(" "), post.url].reject(&:empty?).join("\n")
    "#{fit(post.summary.empty? ? post.title : post.summary, limit - tail.length - 2)}\n#{tail}"
  end

  def setting(post, platform)
    value = post.social[platform]
    value.is_a?(Hash) ? value : {}
  end

  def enabled?(post, platform)
    post.social[platform] != false && setting(post, platform)["enabled"] != false
  end

  def reddit(post, defaults)
    cfg = setting(post, "reddit")
    subs = Array(cfg["subreddits"] || post.categories.flat_map { |c| defaults.dig("subreddits", c) || [] }).uniq
    title = fit(cfg["title"] || post.title, LIMITS["reddit"])
    body = cfg["text"] || "#{post.summary}\n\n#{post.url}"
    list = subs.empty? ? "_No default subreddit for this category. Set `social.reddit.subreddits`._" : subs.map { |s| "- r/#{s}" }.join("\n")
    <<~SECTION
      ## Reddit (submit manually)

      Suggested subreddits:

      #{list}

      Checklist: read the subreddit rules, check the self-promotion limits, and add something useful to the thread instead of only a link.

      **Title:** #{title}

      #{body}
    SECTION
  end

  def devto(post, _defaults)
    cfg = setting(post, "devto")
    tags = Array(cfg["tags"] || post.tags).map { |t| t.downcase.gsub(/[^a-z0-9]/, "") }.reject(&:empty?).uniq.first(4)
    lines = [
      "title: #{post.title.inspect}",
      "published: false",
      "description: #{post.summary.inspect}",
      "tags: #{tags.join(', ')}",
      "canonical_url: #{post.url}",
      (post.image ? "cover_image: #{post.image}" : nil)
    ].compact
    "## dev.to (create as draft)\n\nPaste the article body below the front matter. " \
      "The canonical URL keeps search credit with this blog.\n\n```markdown\n---\n#{lines.join("\n")}\n---\n```\n"
  end

  def hashnode(post, _defaults)
    <<~SECTION
      ## Hashnode (create as draft)

      Import the post and set the **Original article URL** to `#{post.url}`.

      **Subtitle:** #{fit(post.summary, 250)}
    SECTION
  end

  def bluesky(post, _defaults)
    "## Bluesky\n\n#{short_text(post, LIMITS['bluesky'], setting(post, 'bluesky')['text'])}\n"
  end

  def mastodon(post, _defaults)
    "## Mastodon\n\n#{short_text(post, LIMITS['mastodon'], setting(post, 'mastodon')['text'])}\n"
  end

  def hackernews(post, _defaults)
    title = fit(setting(post, "hackernews")["title"] || post.title, LIMITS["hackernews"])
    "## Hacker News (submit manually)\n\n**Title:** #{title}\n\n**URL:** #{post.url}\n"
  end

  def draft_markdown(post, defaults: load_defaults)
    sections = PLATFORMS.select { |p| enabled?(post, p) }.map { |p| public_send(p, post, defaults) }
    "# Social drafts: #{post.title}\n\n**Source:** #{post.url}\n\n#{sections.join("\n")}"
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    options = {
      output_dir: "social-drafts",
      posts: [],
      site_url: ENV.fetch("SITE_URL", "https://HerrickSpencer.github.io"),
      site_build_dir: ENV["SITE_BUILD_DIR"]
    }
    OptionParser.new do |opts|
      opts.banner = "Usage: social_drafts.rb [options] POST.md [POST.md ...]"
      opts.on("--post-list PATH", "Read post paths from a newline-delimited file") do |path|
        options[:posts].concat(File.readlines(path, chomp: true))
      end
      opts.on("--output-dir PATH", "Directory for generated drafts (default: social-drafts)") { |v| options[:output_dir] = v }
      opts.on("--site-url URL", "Canonical site URL") { |v| options[:site_url] = v }
      opts.on("--build-dir PATH", "Jekyll output directory used to skip unpublished posts") { |v| options[:site_build_dir] = v }
    end.parse!(ARGV)
    options[:posts].concat(ARGV)
    raise "At least one Markdown post path is required" if options[:posts].empty?

    FileUtils.mkdir_p(options[:output_dir])
    options[:posts].each do |path|
      post = SocialDrafts.parse_post(path, site_url: options[:site_url])
      if post.nil?
        puts "Skipping #{path}: social drafts are disabled"
        next
      end
      if options[:site_build_dir] && !LinkedInPublisher.published_in_build?(post, options[:site_build_dir])
        puts "Skipping #{path}: post is not present in the production Jekyll build"
        next
      end

      filename = "#{Jekyll::Utils.slugify(post.title)}.md"
      File.write(File.join(options[:output_dir], filename), SocialDrafts.draft_markdown(post))
      puts "Created social draft: #{filename}"
    end
  rescue StandardError => e
    warn "Social draft generation failed: #{e.message}"
    exit 1
  end
end
