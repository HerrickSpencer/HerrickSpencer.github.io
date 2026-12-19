# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../scripts/social_drafts"

class SocialDraftsTest < Minitest::Test
  def with_post(content)
    Dir.mktmpdir do |directory|
      path = File.join(directory, "2026-12-15-example-post.md")
      File.write(path, content)
      yield path
    end
  end

  def parse(path, defaults = {})
    SocialDrafts.parse_post(path, site_url: "https://example.test", defaults: defaults)
  end

  def test_builds_every_platform_from_front_matter
    with_post(<<~POST) do |path|
      ---
      title: Example post
      description: A short hook.
      categories: [DIY]
      tags: [Wood Work, CNC]
      ---
      Body.
    POST
      post = parse(path, "subreddits" => { "DIY" => ["woodworking"] })
      draft = SocialDrafts.draft_markdown(post, defaults: { "subreddits" => { "DIY" => ["woodworking"] } })

      assert_includes draft, "- r/woodworking"
      assert_includes draft, "canonical_url: https://example.test/posts/example-post/"
      assert_includes draft, "tags: woodwork, cnc"
      assert_includes draft, "#WoodWork #CNC"
    end
  end

  def test_short_text_never_cuts_the_url
    with_post(<<~POST) do |path|
      ---
      title: Example post
      description: #{"long " * 200}
      ---
      Body.
    POST
      post = parse(path)
      text = SocialDrafts.short_text(post, 300, nil)

      assert_operator text.length, :<=, 300
      assert text.end_with?(post.url)
    end
  end

  def test_platform_and_post_opt_out
    with_post(<<~POST) do |path|
      ---
      title: Example post
      social:
        reddit: false
        bluesky:
          text: "Hi {{url}}"
      ---
      Body.
    POST
      draft = SocialDrafts.draft_markdown(parse(path), defaults: {})

      refute_includes draft, "## Reddit"
      assert_includes draft, "Hi https://example.test/posts/example-post/"
    end
  end

  def test_skips_excluded_categories_and_disabled_posts
    with_post("---\ntitle: A\ncategories: [Cancer]\n---\nBody\n") do |path|
      assert_nil parse(path, "exclude_categories" => ["Cancer"])
    end
    with_post("---\ntitle: A\nsocial:\n  enabled: false\n---\nBody\n") do |path|
      assert_nil parse(path)
    end
  end
end
