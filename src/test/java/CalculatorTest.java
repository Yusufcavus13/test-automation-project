import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Hizli birim testleri. Etiketsiz -> her zaman kosar. */
public class CalculatorTest {

    @Test
    @DisplayName("Birim Testi: Toplama")
    void testAdd() {
        Calculator calc = new Calculator();
        assertEquals(5, calc.add(2, 3));
    }

    @Test
    @DisplayName("Birim Testi: Negatif sayilarla toplama")
    void testAddNegative() {
        Calculator calc = new Calculator();
        assertEquals(-1, calc.add(2, -3));
    }
}
