package com.skillmirror.history;

import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.function.BiPredicate;

/** Petits calculs de la Phase 8 (sans Spring ni base de données). */
public final class ProgressMath {

    private ProgressMath() {}

    /** Niveau actuel du candidat et niveau exigé par le métier visé pour une compétence. */
    public record Need(int current, int required) {}

    public static double round1(double v) {
        return Math.round(v * 10) / 10.0;
    }

    /** UP / DOWN / STABLE selon la variation (en points de score). */
    public static String trend(double delta) {
        return delta > 1 ? "UP" : delta < -1 ? "DOWN" : "STABLE";
    }

    /** Même formule que GapAnalysisService.compareWithGoal : moyenne de min(niveau / requis, 1). */
    public static double goalPercent(List<Need> needs) {
        if (needs.isEmpty()) return 0;
        double total = 0;
        for (Need n : needs) {
            int required = Math.max(1, n.required());
            total += Math.min(n.current() / (double) required, 1.0);
        }
        return round1(total * 100.0 / needs.size());
    }

    public static int reached(List<Need> needs) {
        int count = 0;
        for (Need n : needs) {
            if (n.current() >= n.required()) count++;
        }
        return count;
    }

    public static boolean levelChanged(Integer previous, int now) {
        return previous == null || previous != now;
    }

    public static boolean goalChanged(Double previousPercent, String previousTitle,
                                      double percent, String title) {
        if (previousPercent == null) return true;
        if (Math.abs(previousPercent - percent) >= 0.1) return true;
        return !Objects.equals(previousTitle, title);
    }

    /** Supprime les points consécutifs identiques (le score est recalculé souvent sans changer). */
    public static <T> List<T> dedupeConsecutive(List<T> items, BiPredicate<T, T> same) {
        List<T> out = new ArrayList<>();
        for (T item : items) {
            if (out.isEmpty() || !same.test(out.get(out.size() - 1), item)) {
                out.add(item);
            }
        }
        return out;
    }
}