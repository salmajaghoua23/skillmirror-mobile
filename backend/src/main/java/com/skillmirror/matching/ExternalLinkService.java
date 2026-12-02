package com.skillmirror.matching;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@Component
public class ExternalLinkService {

    @Value("${skillmirror.matching.indeed-domain:ma.indeed.com}")
    private String indeedDomain;

    public String linkedin(String title, String location) {
        return "https://www.linkedin.com/jobs/search/?keywords=" + enc(title)
                + (blank(location) ? "" : "&location=" + enc(location));
    }

    public String indeed(String title, String location) {
        return "https://" + indeedDomain + "/jobs?q=" + enc(title)
                + (blank(location) ? "" : "&l=" + enc(location));
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s.trim(), StandardCharsets.UTF_8);
    }

    private static boolean blank(String s) {
        return s == null || s.isBlank();
    }
}