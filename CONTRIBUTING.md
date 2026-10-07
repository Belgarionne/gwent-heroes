# Contributing

This document defines the guidelines for contributors to follow when working on this project.

## Issues and Tasks

Before starting work on a new feature:

1. Check the Github [Issues](https://github.com/Belgarionne/gwent-heroes/issues) and [Project](https://github.com/users/Belgarionne/projects/4).
2. Make sure the work is not already being worked on.
3. Either work on an existing task or create a new one.
4. Work should always be associated with a task.

## Branches

This repository uses 1 persistent branch per contributor and follows a few rules.

1. Each persistent branch shall be named after the name or username of its associated contributor.
2. Contributors should only commit to their personal branch.
3. Contributors should only merge main into their own branch if they need new features finished by others.
4. The main branch should always contain the working version of the project that can be run in Godot.
5. No direct commits onto the main branch.

    > **NOTE:** Accidental commits onto main will either be deleted or merged into the commiter's branch if it exists.

## Pull Requests

All changes/merges to main must be submitted through a Github [Pull Request](https://github.com/Belgarionne/gwent-heroes/pulls).

1. Pull requests must be reiviewed and approved by at least 1 other contributor (not themselves).
2. Pull requests should contain the changes to implement a finished, working feature (No unfinished code in a pull request).
3. Pull requests should only contain changes relevant to the issue/task being worked on.
4. Pull requests with large, unnessecary, or unrelated changes may be rejected (no large AI generations).
5. Contributors are responsible for reviewing and attempting to understand AI generated code they submit.

## Godot

This project uses Godot 4.7.2 (latest version at the time of development).

1. Contributors should only use the specified Godot version.
2. Do not modify the [project.godot](game/project.godot) file without permission from the repository owner.
3. Do not commit Godot binary compliation, temporary, or executable files.
4. Do not change the repository's [.gitignore](.gitignore) file without a majority of the contributors accepting the change.
5. Follow the Godot folder structure for the project (don't add assets to outside folders)

## Releases

Only the project owner may publish working releases to Github releases.

## Questions

When in doubt, prioritize keeping the main stable and keeping changes relevant to the task being worked on.