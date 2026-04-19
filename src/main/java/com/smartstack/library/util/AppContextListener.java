package com.smartstack.library.util;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * AppContextListener — Jakarta Servlet 6.0 context lifecycle listener.
 *
 * <p>Bootstraps Hibernate on application start-up and shuts it down cleanly
 * when Tomcat undeploys the WAR. This avoids resource leaks and ensures
 * the EntityManagerFactory is ready before any request arrives.
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[SmartStack] Application starting — initialising Hibernate...");
        // Trigger the static initialiser of HibernateUtil so the EMF is ready
        HibernateUtil.getEntityManagerFactory();
        System.out.println("[SmartStack] Hibernate EntityManagerFactory ready.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[SmartStack] Application stopping — shutting down Hibernate...");
        HibernateUtil.shutdown();
    }
}
