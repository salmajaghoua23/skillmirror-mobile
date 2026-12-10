package com.skillmirror.notification;

public enum NotificationType {
    APPLICATION_RECEIVED,   // recruteur : nouvelle candidature
    APPLICATION_STATUS,     // candidat : statut changé
    ASSESSMENT_COMPLETED,   // candidat : évaluation terminée
    TRAINING_REMINDER,      // candidat : rappel de formation
    JOB_MATCH,              // candidat : nouvelle offre compatible
    NEW_MESSAGE             // les deux : nouveau message
}