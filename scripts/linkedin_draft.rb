# frozen_string_literal: true

require "fileutils"
require "optparse"
require_relative "linkedin_post"

begin
  options = {
    output_dir: "linkedin-drafts",
    posts: [],
    site_url: ENV.fetch("SITE_URL", "https://HerrickSpencer.github.io"),
    site_build_dir: ENV["SITE_BUILD_DIR"]
  }
  parser = OptionParser.new do |opts|
    opts.banner = "Usage: linkedin_draft.rb [options] POST.md [POST.md ...]"
    opts.on("--post-list PATH", "Read post paths from a newline-delimited file") do |path|
      options[:posts].concat(File.readlines(path, chomp: true))
    end
    opts.on("--output-dir PATH", "Directory for generated drafts (default: linkedin-drafts)") do |path|
      options[:output_dir] = path
    end
    opts.on("--site-url URL", "Canonical site URL") do |url|
      options[:site_url] = url
    end
    opts.on("--build-dir PATH", "Jekyll output directory used to skip unpublished posts") do |path|
      options[:site_build_dir] = path
    end
  end
  parser.parse!(ARGV)
  options[:posts].concat(ARGV)
  raise "At least one Markdown post path is required" if options[:posts].empty?

  FileUtils.mkdir_p(options[:output_dir])

  options[:posts].each do |path|
    post = LinkedInPublisher.parse_post(path, site_url: options[:site_url])
    if post.nil?
      puts "Skipping #{path}: LinkedIn publishing is disabled"
      next
    end
    if options[:site_build_dir] && !LinkedInPublisher.published_in_build?(post, options[:site_build_dir])
      puts "Skipping #{path}: post is not present in the production Jekyll build"
      next
    end

    filename = "#{Jekyll::Utils.slugify(post.title)}.md"
    File.write(File.join(options[:output_dir], filename), LinkedInPublisher.draft_markdown(post))
    puts "Created LinkedIn draft: #{filename}"
  end
rescue StandardError => e
  warn "LinkedIn draft generation failed: #{e.message}"
  exit 1
end
