package frc.robot;

import frc.robot.constants.DriverConstants;
import frc.robot.mechanisms.ExampleMechanism;
import org.wpilib.command3.Scheduler;
import org.wpilib.command3.button.CommandGamepad;
import org.wpilib.framework.OpModeRobot;

/**
 * Owns the robot's mechanisms and controllers and runs the command scheduler.
 *
 * <p>What the robot does in each mode lives in op modes: classes in this package annotated
 * {@code @Teleop} or {@code @Autonomous} (see {@link ExampleTeleop} and {@link ExampleAuto}). The
 * driver picks one on the Driver Station, and it gets this robot passed in.
 */
public class Robot extends OpModeRobot {
  final ExampleMechanism exampleMechanism = new ExampleMechanism();
  final CommandGamepad driverController =
      new CommandGamepad(DriverConstants.DRIVER_CONTROLLER_PORT);

  public Robot() {}

  @Override
  public void robotPeriodic() {
    Scheduler.getDefault().run();
  }
}
