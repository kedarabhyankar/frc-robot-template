package frc.robot;

/**
 * Robot-wide numeric and boolean constants, grouped by subsystem in nested classes. Import a nested
 * class directly (e.g. {@code import frc.robot.Constants.OperatorConstants;}) to keep names short.
 */
public final class Constants {
  private Constants() {}

  /** Driver station and controller settings. */
  public static final class OperatorConstants {
    public static final int DRIVER_CONTROLLER_PORT = 0;

    private OperatorConstants() {}
  }

  /** Settings for {@link frc.robot.subsystems.ExampleSubsystem}. */
  public static final class ExampleConstants {
    public static final double RUN_SPEED = 0.5;

    private ExampleConstants() {}
  }
}
