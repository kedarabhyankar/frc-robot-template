package frc.robot;

import edu.wpi.first.wpilibj2.command.Command;
import edu.wpi.first.wpilibj2.command.Commands;
import edu.wpi.first.wpilibj2.command.button.CommandXboxController;
import frc.robot.Constants.OperatorConstants;
import frc.robot.subsystems.ExampleSubsystem;

/** Declares subsystems, binds controller buttons to commands, and picks the autonomous routine. */
public class RobotContainer {
  private final ExampleSubsystem exampleSubsystem = new ExampleSubsystem();

  private final CommandXboxController driverController =
      new CommandXboxController(OperatorConstants.DRIVER_CONTROLLER_PORT);

  public RobotContainer() {
    configureBindings();
  }

  private void configureBindings() {
    driverController.b().whileTrue(exampleSubsystem.runMotorCommand());
  }

  /** Returns the command to run in autonomous. */
  public Command getAutonomousCommand() {
    return Commands.none();
  }
}
