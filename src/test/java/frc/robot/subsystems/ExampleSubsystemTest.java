package frc.robot.subsystems;

import static org.junit.jupiter.api.Assertions.assertEquals;

import edu.wpi.first.hal.HAL;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ExampleSubsystemTest {
  @BeforeEach
  void setUp() {
    HAL.initialize(500, 0);
  }

  @Test
  void motorIsStoppedByDefault() {
    ExampleSubsystem subsystem = new ExampleSubsystem();
    assertEquals(0.0, subsystem.getOutput(), 1e-9);
  }
}
