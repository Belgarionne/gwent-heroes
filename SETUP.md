# Setup

This document explains how to setup this project for development on your computer.

## Requirements

Before setting up the project, make sure to install:

- Git: [git-scm.com](https://git-scm.com/) - Version Control
- Godot 4.7.2: [godotengine.org](https://godotengine.org/) - Game Engine
- Visual Studio Code: [code.visualstudio.com](https://code.visualstudio.com/) - Text editor and IDE

    > **Note:** Any IDE can be used, Visual Studio Code is simply the team's prefered editor.

## 1. Clone the Repository

Using a terminal, clone the project repository using:

```bash
git clone https://github.com/Belgarionne/gwent-heroes.git
cd gwent-heroes
```

Then get the latest changes with:

```bash
git fetch origin
```

## 2. Setup Your Branch

Each contributor works on their own persistent branch named after their name or username instead of directly on main.

First, check if your branch exists already:

```bash
git branch -a
```

If your branch does not exist yet, create and switch to it with:

```bash
git checkout -b yourname
```

Otherwise, use:

```bash
git checkout yourname
```

## 3. Import Into Godot

Open Godot 4.7.2.

Select **Import** from the project menu in Godot and choose the [game/project.godot](game/project.godot) file inside the game folder in the cloned gwent-heroes folder you just made.

Alternatively, if godot is installed on your PATH environment variable, then you can open the project directly from the command line:

```bash
godot --editor game/project.godot
```

## 4. Development

Always make sure you are making changes on your personal branch.

Check what your current branch is with:

```bash
git branch --show-current
```

For rules regarding development and contributions, see: [Contributing.md](CONTRIBUTING.md) 