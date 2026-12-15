package frc.robot.mechanisms;

import org.wpilib.command3.Command;
import org.wpilib.command3.Mechanism;
import org.wpilib.command3.Trigger;

/**
 * An example mechanism. Hardware stays private; the rest of the robot uses it through command
 * factory methods like {@link #exampleCommand()}.
 */
public class ExampleMechanism implements Mechanism {
  public final Trigger exampleCondition = new Trigger(() -> false);

  /**
   * An example command that requires this mechanism. Only one command that requires this mechanism
   * may run at a time - if a command is already running, this command will interrupt it.
   *
   * <p>This example runs indefinitely and prints a message every time it executes.
   *
   * @return An example command.
   */
  public Command exampleCommand() {
    return run(
            coroutine -> {
              int runCount = 0;
              while (true) {
                runCount++;
                System.out.println("Example command run #" + runCount);
                coroutine.yield();
              }
            })
        .named("Example Command");
  }
}
