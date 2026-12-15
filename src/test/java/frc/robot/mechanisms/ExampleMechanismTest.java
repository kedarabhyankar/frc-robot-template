package frc.robot.mechanisms;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.wpilib.command3.Command;
import org.wpilib.hardware.hal.HAL;

class ExampleMechanismTest {
  @BeforeAll
  static void initializeHal() {
    HAL.initialize();
  }

  @Test
  void exampleCommandRequiresTheMechanism() {
    ExampleMechanism mechanism = new ExampleMechanism();
    Command command = mechanism.exampleCommand();

    assertEquals("Example Command", command.name());
    assertTrue(command.requires(mechanism));
  }
}
