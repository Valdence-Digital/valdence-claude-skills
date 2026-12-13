---
name: email-template
description: Use when adding a transactional e-mail (a code, a link, a notification) to a Next.js / TypeScript project. Covers the template name, the HTML render with inline styles, the plain-text version from the same data, the translated content, the send function and its errors, and a test that reads the real mail.
---

# Email Template

A transactional e-mail is a template name, two renders of the same data (HTML and plain text), a content builder
that translates it, and a send function that hands it to the transport. Missing one leaves a template nothing can
send or a mail without its text version.

## 0. The project's addendum

Read `.claude/skill-addenda/email-template.md` at the root of the project if it exists: it names the files (template
names, renderer, sender), the transport (Brevo, Resend, SMTP…), the shared styles and the mail tests, and wins over
this skill wherever the two differ. Without one, take them from the project's `CLAUDE.md`. Where neither says, follow
this skill.

## 1. The template name

Add the template's key to the project's constant of template names (`TEMPLATE_EMAIL_NAMES` or the like): the
content builder and the tests read it, never a string typed twice.

## 2. The HTML render

```ts
/**
 * Renders the HTML of the <name> e-mail.
 * @param data - The values the e-mail shows.
 * @returns The HTML, styles inline.
 * @throws Never.
 */
export function renderNameTemplate(data: NameEmailData): string {
  return `
    <div style='${styles.container}'>
      <h1 style='${styles.header}'>${BRAND}</h1>
      <h2 style='${styles.title}'>${data.title}</h2>
      <p style='${styles.body}'>${data.body}</p>
      <p style='${styles.footer}'>${data.footer}</p>
    </div>
  `;
}
```

- **Inline styles only**: mail clients ignore stylesheets, and many ignore `<style>` too. Shared styles live in one
  object of the renderer.
- A value that comes from a user (a name, a message) is escaped before it enters the HTML.
- The site's address and the brand are constants of the project, never retyped in a template.

## 3. The plain-text render

Every mail is sent with its text version, rendered from the **same data** as the HTML, never derived from the HTML:

```ts
export function renderNameText(data: NameEmailData): string {
  return [BRAND, data.title, data.body, data.footer, SITE].join('\n\n');
}
```

## 4. The content builder

Reads the locale (the request's, or the recipient's stored one for a mail an administrator triggers), translates the
subject and the texts, and returns `{ subject, html, text }`. With locales, the keys go under the project's `emails`
namespace in every locale file, with the same structure.

## 5. The send function

```ts
/**
 * Sends the <name> e-mail through the configured transport.
 * @param email - The recipient's address.
 * @returns Nothing, once the transport accepted the mail.
 * @throws {EmailSendError} When the transport refused it.
 */
export async function sendNameEmail(email: string): Promise<void> {
  const content = await createNameContent();
  await sendEmail(email, content);
}
```

- A refused send **throws** (a typed error such as `EmailSendError`): it is never swallowed. The caller decides
  what the user hears.
- The log line names the error only: never the address, a code, a link or a token.
- Locally the transport is SMTP to Mailpit (or the like), chosen by an environment variable passed on the command
  line; production keeps the provider's API.

## 6. Test the real mail

When the project has mail tests (Mailpit's API), add a case: send the mail, read it back by recipient, check the
subject (read from the messages) and what the HTML **and** the text carry. One recipient per case and per locale.

## 7. Check

```bash
pnpm lint
pnpm typecheck
pnpm test
```
