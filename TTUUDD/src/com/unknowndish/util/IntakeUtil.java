package com.unknowndish.util;

/**
 * Approximate % daily values (educational fixed references).
 */
public final class IntakeUtil {

    private static final double DV_CALORIES = 2000.0;
    private static final double DV_SUGAR_G = 50.0;
    private static final double DV_FAT_G = 78.0;
    private static final double DV_SODIUM_MG = 2300.0;

    private IntakeUtil() {
    }

    public static double pctCalories(double kcal) {
        return ratioToPct(kcal / DV_CALORIES);
    }

    public static double pctSugar(double grams) {
        return ratioToPct(grams / DV_SUGAR_G);
    }

    public static double pctFat(double grams) {
        return ratioToPct(grams / DV_FAT_G);
    }

    public static double pctSodium(double mg) {
        return ratioToPct(mg / DV_SODIUM_MG);
    }

    private static double ratioToPct(double ratio) {
        return ratio * 100.0;
    }
}
