# LinkedIn publishing

The production Pages workflow publishes newly added posts to Herrick Spencer's personal LinkedIn profile after the site deployment succeeds.

## Required repository secrets

Configure these secrets under **Settings → Secrets and variables → Actions**:

- `LINKEDIN_ACCESS_TOKEN`: an OAuth access token with the `w_member_social` permission.
- `LINKEDIN_AUTHOR_URN`: the personal profile URN, such as `urn:li:person:...`.

The workflow sets `LINKEDIN_VERSION` to the current LinkedIn API version. Update that value in `.github/workflows/pages-deploy.yml` when LinkedIn requires a newer version. LinkedIn access tokens expire, so replace the access-token secret when reauthorization is required.

### Create the access token

1. Open the [LinkedIn Developer Portal](https://www.linkedin.com/developers/apps) and create or select an app.
2. On the app's **Products** tab, add **Share on LinkedIn** and **Sign In with LinkedIn using OpenID Connect**.
3. On the **Auth** tab, generate an access token with the `openid`, `profile`, and `w_member_social` scopes.
4. Save the token as the `LINKEDIN_ACCESS_TOKEN` repository secret.

The access token is an OAuth credential, not a value shown on your LinkedIn profile. Keep it only in GitHub Actions Secrets and never commit or share it.

### Find the author URN

Use the access token to request the authenticated member's profile identifier:

```bash
curl -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  https://api.linkedin.com/v2/userinfo
```

If the response contains:

```json
{
  "sub": "abc123xyz"
}
```

save `urn:li:person:abc123xyz` as the `LINKEDIN_AUTHOR_URN` repository secret.

See LinkedIn's [3-legged OAuth documentation](https://learn.microsoft.com/en-us/linkedin/shared/authentication/authorization-code-flow) for the authorization flow.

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

Only newly added Markdown files under `_posts/` in a push to `main` are published. Editing an existing post, scheduled builds, manual runs, and pushes to other branches do not publish to LinkedIn.
