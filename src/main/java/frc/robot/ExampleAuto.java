package frc.robot;

import org.wpilib.opmode.Autonomous;
import org.wpilib.opmode.OpMode;

/** An autonomous routine. Add more classes like this one; each shows up on the Driver Station. */
@Autonomous
public class ExampleAuto implements OpMode {
  public ExampleAuto(Robot robot) {
    robot.exampleMechanism.exampleCondition.whileTrue(robot.exampleMechanism.exampleCommand());
  }
}
