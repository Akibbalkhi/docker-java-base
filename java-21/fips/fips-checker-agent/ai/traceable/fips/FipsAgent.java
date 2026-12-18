package ai.traceable.fips;

import java.lang.instrument.Instrumentation;
import org.bouncycastle.crypto.fips.FipsStatus;

public class FipsAgent {

  /**
   * Called when the agent is started with the JVM using -javaagent option.
   *
   * @param agentArgs Arguments passed to the agent
   * @param inst Instrumentation instance
   */
  public static void premain(String agentArgs, Instrumentation inst) {
    checkFipsStatus();
  }

  /**
   * Called when the agent is attached to a running JVM.
   *
   * @param agentArgs Arguments passed to the agent
   * @param inst Instrumentation instance
   */
  public static void agentmain(String agentArgs, Instrumentation inst) {
    checkFipsStatus();
  }

  private static void checkFipsStatus() {
    System.out.println("\n=== FIPS Status ===");
    try {
      boolean isReady = FipsStatus.isReady();
      String statusMessage = FipsStatus.getStatusMessage();

      System.out.println("FIPS ready: " + isReady);
      System.out.println("Status: " + statusMessage);

      if (isReady) {
        System.out.println("FIPS mode is ENABLED and READY");
      } else {
        System.out.println("FIPS mode is NOT ready");
      }
    } catch (Exception e) {
      System.out.println("Error checking FIPS status: " + e.getMessage());
      e.printStackTrace();
    }
    System.out.println("=== End of FIPS Status ===\n");
  }
}
