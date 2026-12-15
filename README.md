# FRC Robot Template

A command-based Java robot project (WPILib 2026) with formatting, git hooks and
static analysis already set up. Clone it, open it, build. You don't need to set
anything else up.

## Start a new project from this template

1. On GitHub, click **Use this template → Create a new repository**. You get your own copy
   with no history from this one, and CI is already on.
2. Clone your new repo and follow the quick start below.
3. Make it yours: change `rootProject.name` in `settings.gradle` and the title of this
   README. If you use SonarQube, set the keys in `gradle.properties`.
4. Optional: in your repo's *Settings → Branches*, add a rule for `main` that requires the
   **Build, format check and analysis** check, so unformatted code can't be merged.

## Quick start

1. Install [WPILib 2026](https://docs.wpilib.org/en/stable/docs/zero-to-robot/step-2/wpilib-setup.html).
   It provides JDK 17 and the VS Code extension.
2. Clone this repo and run the setup script from its folder (on Windows, run it in Git Bash,
   which comes with Git for Windows):

   ```bash
   ./setup.sh
   ```

   It finds the WPILib JDK (and offers to set `JAVA_HOME` for you), sets your git name
   and email if they're missing, asks for the team number, installs the git hook,
   installs the recommended VS Code extensions, and runs the first build. It's safe to
   run again any time. `./setup.sh --help` lists the non-interactive options.
3. Open the folder:
   - **VS Code** (the WPILib one): accept the recommended extensions if it offers any.
   - **IntelliJ**: *Open* the folder. IntelliJ imports it as a Gradle project. Set the
     Gradle JVM to the WPILib JDK (*Settings > Build Tools > Gradle > Gradle JVM*). The
     setup script prints the exact path. Install the suggested plugins when IntelliJ offers them.

| Task | Command |
| --- | --- |
| Build (also formats your code) | `./gradlew build` |
| Deploy to the robot | `./gradlew deploy` |
| Simulate | `./gradlew simulateJava` |
| Format now | `./gradlew spotlessApply` |
| Full analysis report | `./gradlew analyze` |

## How the guardrails work

Formatting is the only rule that can block you, and it is fixed for you
automatically.

| Tool | What it does | Can it block you? |
| --- | --- | --- |
| **Spotless** (google-java-format) | Formats Java, Gradle, Markdown and YAML files | Formats them for you on every local build. CI fails if code is unformatted. |
| **pre-commit hook** | Runs Spotless on commit and adds the fixed files to your commit | Only if you partially staged a file that it needed to change |
| **javac `-Xlint:all`** | Compiler warnings in your IDE and build output | No |
| **PMD** | Code smells and likely bugs (runs on every build, fast) | No |
| **SpotBugs** | Bytecode-level bug patterns (runs for `analyze` and in CI) | No |
| **JaCoCo** | Test coverage | No |
| **SonarQube for IDE** | Live, in-editor issue highlighting with explanations | No |
| **SonarQube server** (optional) | Team dashboard, history, PR comments | No |

Rules that are noise for robot code are turned off in
[`config/pmd/ruleset.xml`](config/pmd/ruleset.xml) and
[`config/spotbugs/exclude.xml`](config/spotbugs/exclude.xml). Edit those files as the
team decides what's useful.

To leave a block of code exactly as you wrote it (e.g. a hand-aligned table), put
`// spotless:off` before it and `// spotless:on` after it.

If Java isn't available (WPILib not installed, or `JAVA_HOME` not set) or Gradle can't run,
the hook warns and lets the commit through, and CI still checks formatting. Emergency
bypass: `git commit --no-verify`.

## Editor setup details

**IntelliJ.** The *google-java-format* plugin makes *Reformat Code* match Spotless
exactly. The *SonarQube for IDE* plugin (formerly SonarLint) highlights issues as you
type. Both are listed in `.idea/externalDependencies.xml`, so IntelliJ prompts you to
install them. Builds run through Gradle, so they format code and install the hooks too.

**VS Code.** VS Code's built-in Java formatter doesn't match google-java-format, so
format-on-save is turned off for Java. Builds and commits format your code. To format
right away, run *Tasks: Run Task → Format code (Spotless)*. The SonarQube for IDE extension is
in the recommended extensions.

Both editors read `.editorconfig`, so new code starts with the right indentation.

## SonarQube

You get most of SonarQube's value for free with **SonarQube for IDE** in each
developer's editor. It needs no server or account and gives the same rule explanations
in IntelliJ and VS Code.

For a shared dashboard with history and pull request comments, pick one:

- **SonarQube Cloud** (free for public repositories, which most FRC repos are):
  1. Sign in at [sonarcloud.io](https://sonarcloud.io) with GitHub and import the repo.
  2. Put the project key and organization key it shows into `gradle.properties`.
  3. In *Administration > Analysis Method*, turn off *Automatic Analysis*. The
     Gradle build sends results instead, including PMD, SpotBugs and coverage.
  4. Add a `SONAR_TOKEN` repository secret on GitHub. CI then runs `./gradlew sonar`
     on every push and pull request.
- **SonarQube Community Build** (free, self-hosted, e.g. on a mentor's machine or a
  school server via Docker: `docker run -p 9000:9000 sonarqube:community`). Set
  `sonarProjectKey` in `gradle.properties`, leave `sonarOrganization` empty, and add a
  `SONAR_TOKEN` secret plus a `SONAR_HOST_URL` repository variable.

Run it locally with `SONAR_TOKEN=... ./gradlew sonar`.

## Yearly upgrade

The WPILib-specific parts are `build.gradle` (the GradleRIO version and deploy
block), `settings.gradle` (`frcYear`), `gradle/wrapper/gradle-wrapper.properties`,
`.wpilib/wpilib_preferences.json` and `vendordeps/`. The quality tooling lives
separately in `gradle/quality.gradle` and carries over unchanged. Run the WPILib
*Import a WPILib 2027 Gradle project* command (or copy those files from a fresh 2027
template) and keep `apply from: 'gradle/quality.gradle'` plus the extra plugin lines.
