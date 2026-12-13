package regression;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import com.intuit.karate.core.MockServer;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

// Runs the Vaccine Clinic regression suite:  mvn test -Dtest=RegressionRunner
class RegressionRunner {

    static MockServer mock;

    @BeforeAll
    static void startMock() {
        // If a real URL is passed (-Dclinics.baseUrl=...), test that instead of the mock.
        if (System.getProperty("clinics.baseUrl") == null) {
            mock = MockServer.feature("classpath:regression/clinics-mock.feature").http(0).build(); // 0 = any free port
            System.setProperty("clinics.baseUrl", "http://localhost:" + mock.getPort());
        }
    }

    @AfterAll
    static void stopMock() {
        if (mock != null) {
            mock.stop();
            System.clearProperty("clinics.baseUrl");
        }
    }

    @Test
    void runRegression() {
        Results results = Runner.path("classpath:regression")
                .tags("~@ignore")
                .outputCucumberJson(true)
                .reportDir("target/karate-reports-regression") // own folder, so it doesn't overwrite ApiTest's report
                .parallel(5);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
