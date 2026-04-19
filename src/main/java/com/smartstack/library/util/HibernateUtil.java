package com.smartstack.library.util;

import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

/**
 * HibernateUtil — Singleton factory for EntityManagerFactory.
 *
 * <p>On Tomcat (RESOURCE_LOCAL), there is no container to manage the
 * EntityManagerFactory lifecycle, so we do it manually here.
 * The EMF is created once at application startup and closed at shutdown
 * (typically triggered by a ServletContextListener).
 *
 * <p>Usage:
 * <pre>
 *   EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
 * </pre>
 */
public final class HibernateUtil {

    /** Persistence unit name — must match the name in persistence.xml */
    private static final String PERSISTENCE_UNIT_NAME = "SmartStackLibraryPU";

    /**
     * The single shared EntityManagerFactory instance.
     * Created eagerly at class-loading time.
     */
    private static final EntityManagerFactory entityManagerFactory = buildEntityManagerFactory();

    // Private constructor — utility class, not instantiable
    private HibernateUtil() {}

    /**
     * Builds (bootstraps) the EntityManagerFactory from the named persistence unit.
     *
     * @return a fully initialised EntityManagerFactory
     * @throws ExceptionInInitializerError if bootstrapping fails
     */
    private static EntityManagerFactory buildEntityManagerFactory() {
        try {
            return Persistence.createEntityManagerFactory(PERSISTENCE_UNIT_NAME);
        } catch (Exception ex) {
            System.err.println("[HibernateUtil] FATAL: Could not initialise EntityManagerFactory.");
            ex.printStackTrace();
            throw new ExceptionInInitializerError(ex);
        }
    }

    /**
     * Returns the shared EntityManagerFactory.
     * Call {@link EntityManagerFactory#createEntityManager()} on the result
     * to obtain a short-lived EntityManager per request/transaction.
     *
     * @return the shared EntityManagerFactory; never {@code null}
     */
    public static EntityManagerFactory getEntityManagerFactory() {
        return entityManagerFactory;
    }

    /**
     * Shuts down the EntityManagerFactory and releases all resources.
     *
     * <p>Call this method from a {@code ServletContextListener#contextDestroyed}
     * to ensure a clean shutdown when Tomcat undeploys the application.
     */
    public static void shutdown() {
        if (entityManagerFactory != null && entityManagerFactory.isOpen()) {
            entityManagerFactory.close();
            System.out.println("[HibernateUtil] EntityManagerFactory closed.");
        }
    }
}
