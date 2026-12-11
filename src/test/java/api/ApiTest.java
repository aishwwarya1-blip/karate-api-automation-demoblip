package api;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class ApiTest {

    // Runs every feature under src/test/java/api in parallel (helpers tagged @ignore are skipped).
    // Narrow a run from the CLI, e.g.: mvn test -Dkarate.options="--tags @smoke"
    @Test
    void runAllInParallel() {
        Results results = Runner.path("classpath:api")
                .tags("~@ignore")
                .outputCucumberJson(true)
                .parallel(5);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
