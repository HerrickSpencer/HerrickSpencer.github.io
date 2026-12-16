# LinkedIn drafts

The production Pages workflow creates a downloadable LinkedIn draft for newly added posts after the site deployment succeeds. It does not publish to LinkedIn automatically.

## Download a draft

After a post is pushed to `main` and the workflow completes:

1. Open the repository's **Actions** tab.
2. Select the completed **Build and Deploy** workflow run.
3. Download the `linkedin-drafts-<run-id>` artifact.
4. Open the Markdown file and copy the content under `## Post` into LinkedIn for review and publishing.

Draft artifacts are retained for 14 days.

No LinkedIn access token or author URN is required for this workflow. LinkedIn's official API only accepts `PUBLISHED` when creating a post, so the workflow intentionally produces a draft artifact instead.

## Post controls

New posts use this fallback:

```text
Title

Description or excerpt

https://HerrickSpencer.github.io/posts/post-slug/
```

Use optional front matter to customize the text:

```yaml
linkedin:
  text: |
    A custom introduction for LinkedIn.

    {{url}}
```

The supported template tokens are `{{title}}` and `{{url}}`. To skip LinkedIn publishing for a post, use:

```yaml
linkedin:
  enabled: false
```

Only newly added Markdown files under `_posts/` in a push to `main` produce drafts. Editing an existing post, scheduled builds, manual runs, and pushes to other branches do not produce drafts. Future-dated posts and posts with `linkedin.enabled: false` are skipped.
