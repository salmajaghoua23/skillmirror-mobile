package com.skillmirror.common;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Exécute une tâche secondaire (historique, matching...) APRÈS le commit de la transaction en cours,
 * dans une nouvelle transaction. Si la tâche échoue (table manquante, bug...), l'erreur est seulement
 * journalisée : le calcul principal (score) n'est jamais annulé.
 */
@Component
public class AfterCommitRunner {

    private static final Logger log = LoggerFactory.getLogger(AfterCommitRunner.class);

    private final TransactionTemplate tx;

    public AfterCommitRunner(PlatformTransactionManager transactionManager) {
        this.tx = new TransactionTemplate(transactionManager);
        this.tx.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
    }

    public void run(String label, Runnable task) {
        Runnable safe = () -> {
            try {
                tx.executeWithoutResult(status -> task.run());
            } catch (RuntimeException e) {
                log.warn("{} : tâche ignorée ({})", label, e.getMessage());
            }
        };

        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    safe.run();
                }
            });
        } else {
            safe.run();
        }
    }
}