package com.skillmirror.matching;

import java.text.Normalizer;
import java.util.Locale;
import java.util.Map;

public final class SkillAliasNormalizer {

    private SkillAliasNormalizer() {}

    private static final Map<String, String> ALIASES = Map.ofEntries(
            Map.entry("js", "javascript"),
            Map.entry("ecmascript", "javascript"),
            Map.entry("ts", "typescript"),
            Map.entry("springboot", "spring"),
            Map.entry("springframework", "spring"),
            Map.entry("postgres", "postgresql"),
            Map.entry("psql", "postgresql"),
            Map.entry("reactjs", "react"),
            Map.entry("nodejs", "node"),
            Map.entry("vuejs", "vue"),
            Map.entry("angularjs", "angular"),
            Map.entry("expressjs", "express"),
            Map.entry("py", "python"),
            Map.entry("ml", "machinelearning"),
            Map.entry("dl", "deeplearning"),
            Map.entry("k8s", "kubernetes"),
            Map.entry("mongo", "mongodb"),
            Map.entry("cpp", "c++"),
            Map.entry("csharp", "c#"),
            Map.entry("sklearn", "scikitlearn"),
            Map.entry("tf", "tensorflow"),
            Map.entry("html5", "html"),
            Map.entry("css3", "css"),
            Map.entry("sqlserver", "mssql"),
            Map.entry("microsoftsqlserver", "mssql"),
            Map.entry("gitlabci", "cicd"),
            Map.entry("githubactions", "cicd")
    );

    public static String norm(String s) {
        if (s == null) return "";
        String n = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        return n.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9+#]", "");
    }

    public static String canonical(String s) {
        String n = norm(s);
        return ALIASES.getOrDefault(n, n);
    }
}