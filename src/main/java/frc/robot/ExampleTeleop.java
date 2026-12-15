package frc.robot;

import org.wpilib.opmode.OpMode;
import org.wpilib.opmode.Teleop;

/** Driver-controlled mode: binds controller buttons to mechanism commands. */
@Teleop
public class ExampleTeleop implements OpMode {
  public ExampleTeleop(Robot robot) {
    robot.driverController.rightStick().whileTrue(robot.exampleMechanism.exampleCommand());
  }
}
