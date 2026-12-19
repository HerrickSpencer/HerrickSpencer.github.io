# Social and tech-site drafts

When a new post is pushed to `main`, the **Build and Deploy** workflow also creates a `social-drafts-<run-id>` artifact (kept 14 days). It has one Markdown file per post with copy-and-paste drafts for Reddit, dev.to, Hashnode, Bluesky, Mastodon and Hacker News. Nothing is published automatically. LinkedIn drafts are described in [linkedin-publishing.md](linkedin-publishing.md).

## Create drafts locally

```bash
bundle exec ruby scripts/social_drafts.rb --output-dir social-drafts _posts/2026-12-15-solidworks-is-dead-the-rise-of-ai-cad.md
```

## Where the text comes from

Titles are never changed. The `description:` front matter is the subtitle: Chirpy shows it under the post title, and it is used for the SEO and social preview text. Write it as a hook. Drafts use `social.summary`, then `description`, then the first paragraph.

## Optional front matter

```yaml
social:
  summary: Shorter hook for social posts.
  hashtags: [CNC, Woodworking]   # default: first 4 tags
  reddit:
    subreddits: [woodworking]    # default: from _data/social.yml by category
    title: Custom Reddit title
  devto:
    tags: [cnc, diy]             # max 4, letters and numbers only
  bluesky:
    text: "Custom text {{url}}"  # also supports {{title}}
  mastodon:
    text: "Custom text {{url}}"
  hackernews:
    title: Custom title          # cut to 80 characters
```

Turn off one platform with `reddit: false`, or all of them with `social: false` (or `social: {enabled: false}`). Categories listed in `exclude_categories` in `_data/social.yml` (for example `Cancer`) never get drafts.

## Publishing notes

- **Reddit and Hacker News:** submit by hand. Read the subreddit rules and self-promotion limits first.
- **dev.to and Hashnode:** create a draft, and keep the canonical URL pointing to this blog.
- Automatic posting through APIs is a later step and needs repository secrets.
