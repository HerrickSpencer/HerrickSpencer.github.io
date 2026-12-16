# frozen_string_literal: true

require "fileutils"
require_relative "linkedin_post"

begin
  raise "A post list and output directory are required" unless ARGV.length == 2

  post_list, output_dir = ARGV
  site_url = LinkedInPublisher.require_env("SITE_URL")
  site_build_dir = LinkedInPublisher.require_env("SITE_BUILD_DIR")
  FileUtils.mkdir_p(output_dir)

  File.readlines(post_list, chomp: true).each do |path|
    post = LinkedInPublisher.parse_post(path, site_url:)
    if post.nil?
      puts "Skipping #{path}: LinkedIn publishing is disabled"
      next
    end
    unless LinkedInPublisher.published_in_build?(post, site_build_dir)
      puts "Skipping #{path}: post is not present in the production Jekyll build"
      next
    end

    filename = "#{Jekyll::Utils.slugify(post.title)}.md"
    File.write(File.join(output_dir, filename), LinkedInPublisher.draft_markdown(post))
    puts "Created LinkedIn draft: #{filename}"
  end
rescue StandardError => e
  warn "LinkedIn draft generation failed: #{e.message}"
  exit 1
end
