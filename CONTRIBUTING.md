# Contributing to Cloud Mastery

Thank you for helping. Students, engineers and architects all improve this course.

## Ways to help

- Fix a typo, broken link or wrong command.
- Report a confusing explanation through an issue.
- Add an exercise, example or diagram to an existing lesson.
- Write a new lesson or lab listed as pending in [PROJECT-PROGRESS.md](PROJECT-PROGRESS.md).

Open an issue before writing a large new lesson so the work is not duplicated.

## Writing rules

1. Use simple English. Short sentences. Familiar words.
2. Explain every technical term the first time you use it.
3. Explain why before how.
4. Give at least one concrete example for every concept.
5. Do not reuse the same analogy in every lesson.
6. Keep technical accuracy. Simple does not mean wrong.
7. Link to official vendor documentation as the source of truth.

## Lessons and labs

- Copy [templates/LESSON-TEMPLATE.md](templates/LESSON-TEMPLATE.md) for lessons.
- Copy [templates/LAB-TEMPLATE.md](templates/LAB-TEMPLATE.md) for labs.
- Skip template sections that do not apply. Do not pad them.
- One lesson lives in one place. Link to it from other places.

## Commands and code

- Run every command before you submit it. Say which OS and version you used.
- If you could not test a command, mark it with `> Untested:` and the reason.
- Show the expected output.
- Never include real credentials, keys, account IDs or passwords. Use placeholders like `<your-bucket-name>`.
- Labs that create paid cloud resources must have a cost warning at the top and cleanup steps at the end.

## Pull requests

1. Fork the repository and create a branch.
2. Make your change.
3. Run the checks locally if you can:

   ```bash
   npx markdownlint-cli2 "**/*.md"
   npx cspell "**/*.md"
   ```

4. Open a pull request and fill in the template.

GitHub Actions runs Markdown lint, spell check and link check on every pull request.

## Third-party content

Only add content you wrote or content whose license allows reuse. Credit the source with a link. Do not copy text from paid courses, books or vendor training.

## Code of conduct

Everyone must follow the [Code of Conduct](CODE_OF_CONDUCT.md).
