package com.unknowndish.util;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class AdditiveRanking {

    public enum RiskLevel {
        LOW,
        MEDIUM,
        HIGH
    }

    public static final class RankedAdditive {
        private final String label;
        private final RiskLevel level;

        public RankedAdditive(String label, RiskLevel level) {
            this.label = label;
            this.level = level;
        }

        public String getLabel() {
            return label;
        }

        public RiskLevel getLevel() {
            return level;
        }
    }

    private static final Map<String, RiskLevel> DICT = new LinkedHashMap<>();

    static {
        put("sodium nitrite", RiskLevel.HIGH);
        put("sodium nitrate", RiskLevel.HIGH);
        put("butylated hydroxyanisole", RiskLevel.HIGH);
        put("bha", RiskLevel.HIGH);
        put("bht", RiskLevel.MEDIUM);
        put("potassium bromate", RiskLevel.HIGH);
        put("propylene glycol", RiskLevel.MEDIUM);
        put("sodium benzoate", RiskLevel.MEDIUM);
        put("benzoate", RiskLevel.MEDIUM);
        put("yellow 5", RiskLevel.MEDIUM);
        put("yellow 6", RiskLevel.MEDIUM);
        put("red 40", RiskLevel.MEDIUM);
        put("tartrazine", RiskLevel.MEDIUM);
        put("aspartame", RiskLevel.MEDIUM);
        put("acesulfame", RiskLevel.MEDIUM);
        put("sucralose", RiskLevel.LOW);
        put("stevia", RiskLevel.LOW);
        put("monosodium glutamate", RiskLevel.MEDIUM);
        put("msg", RiskLevel.MEDIUM);
        put("carrageenan", RiskLevel.MEDIUM);
        put("polysorbate", RiskLevel.MEDIUM);
        put("xanthan gum", RiskLevel.LOW);
        put("guar gum", RiskLevel.LOW);
        put("citric acid", RiskLevel.LOW);
        put("phosphoric acid", RiskLevel.MEDIUM);
        put("high fructose corn syrup", RiskLevel.MEDIUM);
        put("hfcs", RiskLevel.MEDIUM);
        put("partially hydrogenated", RiskLevel.HIGH);
        put("trans fat", RiskLevel.HIGH);
    }

    private static void put(String key, RiskLevel level) {
        DICT.put(key.toLowerCase(Locale.ROOT), level);
    }

    private AdditiveRanking() {
    }

    public static String levelCssClass(RiskLevel lvl) {
        if (lvl == null) {
            return "risk-low";
        }
        switch (lvl) {
            case HIGH:
                return "risk-high";
            case MEDIUM:
                return "risk-medium";
            default:
                return "risk-low";
        }
    }

    public static List<RankedAdditive> rankFromText(String ingredients) {
        if (ingredients == null || ingredients.trim().isEmpty()) {
            return Collections.emptyList();
        }
        String hay = ingredients.toLowerCase(Locale.ROOT);
        List<RankedAdditive> out = new ArrayList<>();
        for (Map.Entry<String, RiskLevel> e : DICT.entrySet()) {
            if (hay.contains(e.getKey())) {
                out.add(new RankedAdditive(titleCasePhrase(e.getKey()), e.getValue()));
            }
        }
        out.sort(Comparator.comparing(RankedAdditive::getLevel).reversed()
                .thenComparing(RankedAdditive::getLabel, String.CASE_INSENSITIVE_ORDER));
        return out;
    }

    private static String titleCasePhrase(String s) {
        String[] parts = s.split(" ");
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < parts.length; i++) {
            if (i > 0) {
                sb.append(' ');
            }
            if (parts[i].isEmpty()) {
                continue;
            }
            sb.append(Character.toUpperCase(parts[i].charAt(0)));
            if (parts[i].length() > 1) {
                sb.append(parts[i].substring(1));
            }
        }
        return sb.toString();
    }
}
