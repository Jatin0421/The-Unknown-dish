package com.unknowndish.service;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

import javax.servlet.http.HttpServletRequest;

import com.unknowndish.model.Food;
import com.unknowndish.model.UserProfile;
import com.unknowndish.util.AdditiveRanking;
import com.unknowndish.util.AdditiveRanking.RankedAdditive;
import com.unknowndish.util.AdditiveRanking.RiskLevel;
import com.unknowndish.util.IntakeUtil;

public final class AnalysisService {

    private static final List<String> ALLERGEN_KEYS = Arrays.asList(
            "peanut", "tree nut", "almond", "cashew", "walnut", "pecan", "hazelnut",
            "milk", "dairy", "lactose", "whey", "casein",
            "egg",
            "soy", "soya",
            "wheat", "gluten", "barley", "rye",
            "fish", "shellfish", "crustacean", "shrimp", "lobster", "crab",
            "sesame", "mustard", "sulfite", "celery", "lupin", "mollusc");

    private AnalysisService() {
    }

    public static void populateRequest(HttpServletRequest request, Food food, UserProfile profile) {
        String text = food.getIngredients() == null ? "" : food.getIngredients();
        String lower = text.toLowerCase(Locale.ROOT);

        double pctCalories = IntakeUtil.pctCalories(food.getCalories());
        double pctSugar = IntakeUtil.pctSugar(food.getSugar());
        double pctFat = IntakeUtil.pctFat(food.getFat());
        double pctSodium = IntakeUtil.pctSodium(food.getSodium());

        request.setAttribute("food", food);
        request.setAttribute("pctCalories", pctCalories);
        request.setAttribute("pctSugar", pctSugar);
        request.setAttribute("pctFat", pctFat);
        request.setAttribute("pctSodium", pctSodium);

        double macroLoad = (pctCalories + pctSugar + pctFat + pctSodium) / 4.0;
        request.setAttribute("macroLoad", macroLoad);
        request.setAttribute("nutritionBand", bandForMacroLoad(macroLoad));

        int transparencyScore = computeTransparencyScore(text, lower);
        request.setAttribute("transparencyScore", transparencyScore);
        request.setAttribute("honestyMeter", honestyLabel(transparencyScore));
        request.setAttribute("honestyClass", honestyClass(transparencyScore));

        List<RankedAdditive> ranked = AdditiveRanking.rankFromText(text);
        request.setAttribute("rankedAdditives", ranked);
        request.setAttribute("overallTone", overallTone(ranked));
        request.setAttribute("overallToneClass", overallToneClass(ranked));

        request.setAttribute("additives", simpleAdditiveHits(lower));
        request.setAttribute("ingredientSummary", ingredientSummary(text));
        request.setAttribute("allergens", allergenHits(lower));
        request.setAttribute("personalAllergenNotes", personalHits(lower, profile));
        request.setAttribute("dietFlags", dietFlags(lower, profile));
        request.setAttribute("chemicalLines", chemicalDecoder(lower));
        request.setAttribute("shortTerm", shortTermNotes(ranked, lower));
        request.setAttribute("longTerm", longTermNotes(ranked, macroLoad));
        request.setAttribute("alternatives", alternatives(lower, ranked));
        request.setAttribute("nonConsumableAlternatives", nonConsumableAlternatives(lower));
    }

    private static String bandForMacroLoad(double macroLoad) {
        if (macroLoad < 20) {
            return "Light load";
        }
        if (macroLoad < 45) {
            return "Moderate load";
        }
        return "Heavy load";
    }

    private static int computeTransparencyScore(String raw, String lower) {
        int score = 100;
        int len = raw.length();
        score -= Math.min(30, len / 40);
        List<RankedAdditive> ranked = AdditiveRanking.rankFromText(raw);
        score -= ranked.size() * 4;
        long commaCount = raw.chars().filter(c -> c == ',').count();
        score -= (int) Math.min(15, commaCount);
        return Math.max(0, Math.min(100, score));
    }

    private static String honestyLabel(int transparencyScore) {
        if (transparencyScore >= 75) {
            return "Mostly transparent label";
        }
        if (transparencyScore >= 45) {
            return "Mixed readability";
        }
        return "Dense / hard to scan";
    }

    private static String honestyClass(int transparencyScore) {
        if (transparencyScore >= 75) {
            return "meter-safe";
        }
        if (transparencyScore >= 45) {
            return "meter-moderate";
        }
        return "meter-risk";
    }

    private static String overallTone(List<RankedAdditive> ranked) {
        if (ranked.isEmpty()) {
            return "No flagged additives matched";
        }
        RiskLevel max = RiskLevel.LOW;
        for (RankedAdditive r : ranked) {
            if (r.getLevel().ordinal() > max.ordinal()) {
                max = r.getLevel();
            }
        }
        if (max == RiskLevel.HIGH) {
            return "Elevated additive concern";
        }
        if (max == RiskLevel.MEDIUM) {
            return "Some additives to review";
        }
        return "Mostly common / mild additives";
    }

    private static String overallToneClass(List<RankedAdditive> ranked) {
        if (ranked.isEmpty()) {
            return "tone-safe";
        }
        RiskLevel max = RiskLevel.LOW;
        for (RankedAdditive r : ranked) {
            if (r.getLevel().ordinal() > max.ordinal()) {
                max = r.getLevel();
            }
        }
        if (max == RiskLevel.HIGH) {
            return "tone-risk";
        }
        if (max == RiskLevel.MEDIUM) {
            return "tone-moderate";
        }
        return "tone-safe";
    }

    private static List<String> simpleAdditiveHits(String lower) {
        List<String> hits = new ArrayList<>();
        String[] keys = { "preservative", "color", "colour", "emulsifier", "stabilizer", "stabiliser",
                "artificial flavor", "artificial flavour", "sweetener", "thickener" };
        for (String k : keys) {
            if (lower.contains(k)) {
                hits.add("Keyword: " + k);
            }
        }
        return hits;
    }

    private static List<String> ingredientSummary(String text) {
        if (text == null || text.trim().isEmpty()) {
            return Collections.singletonList("No ingredient text was provided.");
        }
        String[] parts = text.split("[,\\n;]+");
        List<String> lines = new ArrayList<>();
        int n = Math.min(12, parts.length);
        for (int i = 0; i < n; i++) {
            String p = parts[i].trim();
            if (!p.isEmpty()) {
                lines.add((i + 1) + ". " + p);
            }
        }
        if (parts.length > n) {
            lines.add("… plus " + (parts.length - n) + " more fragments.");
        }
        return lines;
    }

    private static List<String> allergenHits(String lower) {
        List<String> out = new ArrayList<>();
        for (String k : ALLERGEN_KEYS) {
            if (lower.contains(k)) {
                out.add("Possible allergen mention: " + k);
            }
        }
        return out;
    }

    private static List<String> personalHits(String lower, UserProfile profile) {
        if (profile == null) {
            return Collections.emptyList();
        }
        Set<String> tokens = tokenize(profile.getAllergies());
        tokens.addAll(tokenize(profile.getHealthNotes()));
        List<String> out = new ArrayList<>();
        for (String t : tokens) {
            if (t.length() < 3) {
                continue;
            }
            if (lower.contains(t)) {
                out.add("Overlap with your notes: \"" + t + "\" appears in ingredients.");
            }
        }
        return out;
    }

    private static List<String> dietFlags(String lower, UserProfile profile) {
        if (profile == null) {
            return Collections.emptyList();
        }
        String dr = profile.getDietaryRestrictions();
        if (dr == null || dr.trim().isEmpty()) {
            return Collections.emptyList();
        }
        String d = dr.toLowerCase(Locale.ROOT);
        List<String> flags = new ArrayList<>();
        if (d.contains("vegan") && (lower.contains("milk") || lower.contains("whey") || lower.contains("egg")
                || lower.contains("honey") || lower.contains("casein"))) {
            flags.add("Vegan flag: animal-derived terms detected in ingredients.");
        }
        if (d.contains("vegetarian") && (lower.contains("gelatin") || lower.contains("anchovy")
                || lower.contains("fish") || lower.contains("pork"))) {
            flags.add("Vegetarian flag: possible animal ingredients.");
        }
        if (d.contains("gluten") && (lower.contains("wheat") || lower.contains("barley")
                || lower.contains("rye") || lower.contains("gluten"))) {
            flags.add("Gluten-related ingredients present.");
        }
        if (d.contains("halal") && (lower.contains("pork") || lower.contains("lard")
                || lower.contains("gelatin"))) {
            flags.add("Halal review: pork / gelatin / lard keywords found.");
        }
        if (d.contains("kosher") && (lower.contains("shellfish") || lower.contains("pork"))) {
            flags.add("Kosher review: shellfish / pork keywords found.");
        }
        return flags;
    }

    private static Set<String> tokenize(String blob) {
        if (blob == null || blob.trim().isEmpty()) {
            return Collections.emptySet();
        }
        Set<String> out = new LinkedHashSet<>();
        for (String part : blob.split("[,\\n;]+")) {
            String t = part.trim().toLowerCase(Locale.ROOT);
            if (t.length() >= 3) {
                out.add(t);
            }
        }
        return out;
    }

    private static List<String> chemicalDecoder(String lower) {
        List<String> lines = new ArrayList<>();
        MapEntry[] entries = {
                new MapEntry("sodium benzoate", "Preservative that limits microbial growth in acidic foods."),
                new MapEntry("citric acid", "Acidulant / flavor; generally GRAS in typical amounts."),
                new MapEntry("xanthan gum", "Thickener from fermentation; common in dressings and sauces."),
                new MapEntry("lecithin", "Emulsifier often from soy or sunflower."),
                new MapEntry("monosodium glutamate", "Flavor enhancer; some people report sensitivity."),
                new MapEntry("msg", "Flavor enhancer; some people report sensitivity."),
                new MapEntry("carrageenan", "Thickener from seaweed; debated GI sensitivity in some reviews."),
                new MapEntry("maltodextrin", "Carb powder used as filler or carrier."),
                new MapEntry("natural flavors", "Umbrella term; specific molecules are not listed."),
                new MapEntry("artificial flavors", "Synthetic flavor chemistry; not ingredient-specific on label.")
        };
        for (MapEntry e : entries) {
            if (lower.contains(e.key)) {
                lines.add(e.key + " — " + e.value);
            }
        }
        if (lines.isEmpty()) {
            lines.add("No dictionary matches for common additive blurbs in this text.");
        }
        return lines;
    }

    private static List<String> shortTermNotes(List<RankedAdditive> ranked, String lower) {
        List<String> n = new ArrayList<>();
        if (lower.contains("caffeine")) {
            n.add("Caffeine may affect sleep or anxiety in sensitive people (short term).");
        }
        if (containsAny(lower, "capsaicin", "chili", "hot pepper")) {
            n.add("Spicy components can irritate GI tract short term for some.");
        }
        boolean high = ranked.stream().anyMatch(r -> r.getLevel() == RiskLevel.HIGH);
        if (high) {
            n.add("Some flagged additives are associated with higher scrutiny; moderation is sensible.");
        }
        if (n.isEmpty()) {
            n.add("No specific short-term flags beyond general moderation.");
        }
        return n;
    }

    private static List<String> longTermNotes(List<RankedAdditive> ranked, double macroLoad) {
        List<String> n = new ArrayList<>();
        if (macroLoad > 50) {
            n.add("Higher routine %DV load may contribute to long-term cardiometabolic risk patterns.");
        }
        if (ranked.stream().anyMatch(r -> r.getLevel() == RiskLevel.HIGH)) {
            n.add("Frequent intake of higher-scrutiny additives is worth discussing with a clinician.");
        }
        if (n.isEmpty()) {
            n.add("Long-term risk is dominated by overall diet pattern, not a single product.");
        }
        return n;
    }

    private static List<String> alternatives(String lower, List<RankedAdditive> ranked) {
        List<String> a = new ArrayList<>();
        if (lower.contains("high fructose corn syrup") || lower.contains("hfcs")) {
            a.add("Try products sweetened with simpler sugars or smaller portion sizes.");
        }
        if (lower.contains("partially hydrogenated") || lower.contains("trans fat")) {
            a.add("Seek versions without partially hydrogenated oils.");
        }
        if (ranked.stream().anyMatch(r -> r.getLabel().toLowerCase(Locale.ROOT).contains("nitrite"))) {
            a.add("Consider uncured / nitrate-free deli options if this category is a staple.");
        }
        if (a.isEmpty()) {
            a.add("Look for shorter ingredient lists in the same food category.");
        }
        return a;
    }

    private static List<String> nonConsumableAlternatives(String lower) {
        List<String> a = new ArrayList<>();
        if (containsAny(lower, "milk", "dairy", "whey")) {
            a.add("Oat-based soaps or non-dairy skincare products for sensitive skin.");
        }
        if (containsAny(lower, "honey", "beeswax")) {
            a.add("Beeswax wraps for food storage instead of consumption.");
        }
        if (containsAny(lower, "caffeine", "coffee")) {
            a.add("Coffee scrub for body exfoliation instead of drinking.");
        }
        if (containsAny(lower, "sugar")) {
            a.add("DIY sugar lip scrub instead of dietary consumption.");
        }
        if (containsAny(lower, "olive", "oil")) {
            a.add("Olive oil based natural soaps or wood polish.");
        }
        if (a.isEmpty()) {
            a.add("Consider exploring sustainable, related lifestyle items (e.g., natural fiber clothing, eco-friendly kitchenware).");
        }
        return a;
    }

    private static boolean containsAny(String lower, String... keys) {
        for (String k : keys) {
            if (lower.contains(k)) {
                return true;
            }
        }
        return false;
    }

    private static final class MapEntry {
        final String key;
        final String value;

        MapEntry(String key, String value) {
            this.key = key;
            this.value = value;
        }
    }
}
