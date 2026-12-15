# FRC Robot Template

A Java robot project for WPILib 2027 and Systemcore (Java 25, Commands v3) with
formatting, git hooks and static analysis already set up. Clone it, run the setup script,
build. You don't need to set anything else up.

> **WPILib 2027 is in pre-release.** This template is pinned to `2027.0.0-alpha-8`, the newest
> build published so far. See [Moving to a newer 2027 build](#moving-to-a-newer-2027-build)
> for the few lines to change when the beta or the final release comes out.

## Start a new project from this template

1. On GitHub, click **Use this template → Create a new repository**. You get your own copy
   with no history from this one, and CI is already on.
2. Clone your new repo and follow the quick start below.
3. Make it yours: change `rootProject.name` in `settings.gradle` and the title of this
   README. If you use SonarQube, set the keys in `gradle.properties`.
4. Optional: in your repo's *Settings → Branches*, add a rule for `main` that requires the
   **Build, format check and analysis** check, so unformatted code can't be merged.

## Quick start

1. Install WPILib 2027 from the [WPILib releases page](https://github.com/wpilibsuite/allwpilib/releases)
   (pick the same version as the template, see above). It provides JDK 25 and the VS Code extension.
2. Clone this repo and run the setup script from its folder (on Windows, run it in Git Bash,
   which comes with Git for Windows):

   ```bash
   ./setup.sh
   ```

   If WPILib isn't installed, it offers to download and run the installer: the newest stable
   release for the project's year, or, before one exists, a pre-release you pick from a list
   (the version this project builds with is the default). The download is checked against
   WPILib's published SHA256 hash. `./setup.sh --install-wpilib` does this even when WPILib is
   already installed.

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
| Deploy to Systemcore | `./gradlew deploy` |
| Simulate | `./gradlew simulateJava` |
| Format now | `./gradlew spotlessApply` |
| Full analysis report | `./gradlew analyze` |

## Project layout

The robot code follows WPILib's 2027 Commands v3 template:

| Path | What goes there |
| --- | --- |
| `src/main/java/frc/robot/Robot.java` | Creates the mechanisms and controllers, runs the scheduler |
| `src/main/java/frc/robot/mechanisms/` | One class per mechanism (drivetrain, intake, ...), with command factory methods |
| `src/main/java/frc/robot/ExampleTeleop.java` | Op modes: classes annotated `@Teleop` or `@Autonomous`. Each one shows up on the Driver Station. |
| `src/main/java/frc/robot/constants/` | Ports, IDs and tuning numbers |
| `src/main/deploy/` | Files copied to `/home/systemcore/deploy` on the robot |
| `vendordeps/` | Vendor libraries (`CommandsV3.json` is WPILib's command library) |

**Deploys write as little as possible to Systemcore's storage.** Your code and each library
deploy as separate files, and files that haven't changed are skipped. A normal deploy
writes only your own small jar; libraries are rewritten only when their version changes.
Keep `deleteOldFiles = false` in `build.gradle` for the same reason. If you log data on the
robot, write the logs to a USB drive rather than the internal storage.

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

## Moving to a newer 2027 build

WPILib's beta and final release change a few names, so when you switch versions:

1. `build.gradle`: set the `org.wpilib.GradleRIO` version (for example `2027.0.0-beta-1`). From
   beta 1 on, also change `getTargetTypeClass('SystemCore')` to `getTargetTypeClass('Systemcore')`.
2. `vendordeps/CommandsV3.json`: replace it with the copy from the new WPILib install
   (`~/wpilib/<version>/vendordeps/`) or from the matching
   [allwpilib release tag](https://github.com/wpilibsuite/allwpilib/tree/main/commandsv3). Don't edit
   the year by hand: GradleRIO checks it, and an edited file breaks at runtime.
3. `.wpilib/wpilib_preferences.json`: set `projectYear` to the same value as `wpilibYear` in that
   vendordep file (for example `2027_beta1`).
4. Update every other vendor library (REV, CTRE, ...) to the version built for the new WPILib.
5. If WPILib's release notes name a new Gradle version, update `distributionUrl` in
   `gradle/wrapper/gradle-wrapper.properties`.

Then run `./gradlew build`. `settings.gradle` and `setup.sh` already find any WPILib 2027
install, so they don't need changes. The quality tooling in `gradle/quality.gradle` carries
over unchanged.

For a later season, do the same with that year's WPILib template: keep
`apply from: 'gradle/quality.gradle'` and the extra plugin lines in `build.gradle`.
