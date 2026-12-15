package frc.robot.subsystems;

import edu.wpi.first.wpilibj2.command.Command;
import edu.wpi.first.wpilibj2.command.SubsystemBase;
import frc.robot.Constants.ExampleConstants;

/**
 * A placeholder subsystem showing the recommended shape: hardware is private, and the outside world
 * interacts through command factory methods. Replace with real hardware (e.g. a motor controller).
 */
public class ExampleSubsystem extends SubsystemBase {
  private double output;

  /** Returns a command that runs the motor while scheduled and stops it when it ends. */
  public Command runMotorCommand() {
    return startEnd(() -> setOutput(ExampleConstants.RUN_SPEED), () -> setOutput(0.0))
        .withName("RunExampleMotor");
  }

  /** The last output sent to the motor, from -1.0 to 1.0. */
  public double getOutput() {
    return output;
  }

  private void setOutput(double output) {
    this.output = Math.max(-1.0, Math.min(1.0, output));
  }
}
