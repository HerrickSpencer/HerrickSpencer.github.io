# frozen_string_literal: true

require "minitest/autorun"
require "fileutils"
require "tmpdir"
require_relative "../scripts/linkedin_post"

class LinkedInPublishTest < Minitest::Test
  def with_post(content)
    Dir.mktmpdir do |directory|
      path = File.join(directory, "2026-12-15-example-post.md")
      File.write(path, content)
      yield path
    end
  end

  def test_builds_default_post_from_description_and_canonical_url
    with_post(<<~POST) do |path|
      ---
      title: Example post
      description: A short description.
      ---
      Body text.
    POST
      post = LinkedInPublisher.parse_post(path, site_url: "https://example.test")

      assert_equal "https://example.test/posts/example-post/", post.url
      assert_equal "Example post\n\nA short description.\n\nhttps://example.test/posts/example-post/", post.text
    end
  end

  def test_supports_custom_text_and_template_tokens
    with_post(<<~POST) do |path|
      ---
      title: Example post
      linkedin:
        text: "Read {{title}}: {{url}}"
      ---
      Body text.
    POST
      post = LinkedInPublisher.parse_post(path, site_url: "https://example.test")

      assert_equal "Read Example post: https://example.test/posts/example-post/", post.text
    end
  end

  def test_can_disable_linkedin_drafts
    with_post(<<~POST) do |path|
      ---
      title: Example post
      linkedin:
        enabled: false
      ---
      Body text.
    POST

      assert_nil LinkedInPublisher.parse_post(path, site_url: "https://example.test")
    end
  end

  def test_formats_a_markdown_draft
    post = LinkedInPublisher::Post.new(
      title: "Example",
      text: "Example text",
      url: "https://example.test/posts/example/",
      path: "example.md"
    )

    draft = LinkedInPublisher.draft_markdown(post)

    assert_includes draft, "# LinkedIn draft: Example"
    assert_includes draft, "**Source:** https://example.test/posts/example/"
    assert_includes draft, "Example text"
  end

  def test_only_publishes_posts_present_in_the_production_build
    post = LinkedInPublisher::Post.new(
      title: "Example",
      text: "Example text",
      url: "https://example.test/posts/example/",
      path: "example.md"
    )

    Dir.mktmpdir do |directory|
      refute LinkedInPublisher.published_in_build?(post, directory)
      FileUtils.mkdir_p(File.join(directory, "posts", "example"))
      File.write(File.join(directory, "posts", "example", "index.html"), "")
      assert LinkedInPublisher.published_in_build?(post, directory)
    end
  end
end
