import static org.junit.jupiter.api.Assertions.assertEquals;

import com.microsoft.playwright.Browser;
import com.microsoft.playwright.BrowserType;
import com.microsoft.playwright.Page;
import com.microsoft.playwright.Playwright;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

/**
 * Yavas tarayici testleri. "e2e" etiketli -> varsayilan kosuda ATLANIR.
 * Calistirmak icin: mvn verify -Pe2e
 */
@Tag("e2e")
public class WebE2ETest {

    @Test
    @DisplayName("UI Testi: Web Sayfasi Basligi")
    void testPlaywright() {
        try (Playwright playwright = Playwright.create()) {
            Browser browser =
                    playwright.chromium().launch(new BrowserType.LaunchOptions().setHeadless(true));
            Page page = browser.newPage();
            page.navigate("https://example.com");
            assertEquals("Example Domain", page.title());
            browser.close();
        }
    }
}
