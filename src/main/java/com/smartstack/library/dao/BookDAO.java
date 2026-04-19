package com.smartstack.library.dao;

import com.smartstack.library.model.Book;
import com.smartstack.library.util.HibernateUtil;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.TypedQuery;

import java.util.Collections;
import java.util.List;
import java.util.Optional;

/**
 * BookDAO — Data Access Object for the {@link Book} entity.
 *
 * <p>Manages all CRUD operations using Jakarta Persistence (JPA 3.1) with
 * RESOURCE_LOCAL transactions. Every method that mutates state explicitly
 * manages the {@link EntityTransaction} lifecycle.
 *
 * <p>This is a plain POJO — no EJB, CDI, or Spring annotations are used,
 * making it fully compatible with Apache Tomcat 10+.
 */
public class BookDAO {

    // ----------------------------------------------------------------
    // CREATE
    // ----------------------------------------------------------------

    /**
     * Persists a new {@link Book} to the database.
     *
     * @param book the book to save (id must be null)
     * @return the saved book with its generated id populated
     * @throws RuntimeException if the transaction fails
     */
    public Book save(Book book) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(book);
            tx.commit();
            return book;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            throw new RuntimeException("Failed to save book: " + e.getMessage(), e);
        } finally {
            em.close();
        }
    }

    // ----------------------------------------------------------------
    // READ
    // ----------------------------------------------------------------

    /**
     * Finds a {@link Book} by its primary key.
     *
     * @param id the book id
     * @return an {@link Optional} containing the book, or empty if not found
     */
    public Optional<Book> findById(Long id) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            Book book = em.find(Book.class, id);
            return Optional.ofNullable(book);
        } finally {
            em.close();
        }
    }

    /**
     * Finds a {@link Book} by its ISBN.
     *
     * @param isbn the ISBN string
     * @return an {@link Optional} containing the book, or empty if not found
     */
    public Optional<Book> findByIsbn(String isbn) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            TypedQuery<Book> query = em.createQuery(
                    "SELECT b FROM Book b WHERE b.isbn = :isbn", Book.class);
            query.setParameter("isbn", isbn);
            List<Book> results = query.getResultList();
            return results.isEmpty() ? Optional.empty() : Optional.of(results.get(0));
        } finally {
            em.close();
        }
    }

    /**
     * Returns all books ordered by title ascending.
     *
     * @return a list of all books; never {@code null}
     */
    public List<Book> findAll() {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            return em.createQuery("SELECT b FROM Book b ORDER BY b.title ASC", Book.class)
                     .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        } finally {
            em.close();
        }
    }

    /**
     * Returns all books where {@code isAvailable = true}.
     *
     * @return a list of available books
     */
    public List<Book> findAvailable() {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            return em.createQuery(
                    "SELECT b FROM Book b WHERE b.isAvailable = true ORDER BY b.title ASC",
                    Book.class).getResultList();
        } finally {
            em.close();
        }
    }

    /**
     * Full-text search across title and author fields (case-insensitive).
     *
     * @param keyword the search term
     * @return matching books, or all books if keyword is blank
     */
    public List<Book> search(String keyword) {
        if (keyword == null || keyword.isBlank()) {
            return findAll();
        }
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            String pattern = "%" + keyword.toLowerCase() + "%";
            TypedQuery<Book> query = em.createQuery(
                    "SELECT b FROM Book b WHERE LOWER(b.title) LIKE :kw OR LOWER(b.author) LIKE :kw ORDER BY b.title ASC",
                    Book.class);
            query.setParameter("kw", pattern);
            return query.getResultList();
        } finally {
            em.close();
        }
    }

    // ----------------------------------------------------------------
    // UPDATE
    // ----------------------------------------------------------------

    /**
     * Updates an existing {@link Book}.
     *
     * @param book the book with updated fields (must have a valid id)
     * @return the merged (updated) book
     * @throws RuntimeException if the transaction fails
     */
    public Book update(Book book) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            Book merged = em.merge(book);
            tx.commit();
            return merged;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            throw new RuntimeException("Failed to update book id=" + book.getId() + ": " + e.getMessage(), e);
        } finally {
            em.close();
        }
    }

    /**
     * Toggles the availability status of a book.
     *
     * @param id          the book id
     * @param isAvailable the new availability flag
     * @throws RuntimeException if the book is not found or transaction fails
     */
    public void updateAvailability(Long id, boolean isAvailable) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            Book book = em.find(Book.class, id);
            if (book == null) {
                throw new IllegalArgumentException("Book not found with id: " + id);
            }
            book.setAvailable(isAvailable);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            throw new RuntimeException("Failed to update availability for book id=" + id, e);
        } finally {
            em.close();
        }
    }

    // ----------------------------------------------------------------
    // DELETE
    // ----------------------------------------------------------------

    /**
     * Deletes a book by its primary key.
     *
     * @param id the book id to delete
     * @throws RuntimeException if the book is not found or transaction fails
     */
    public void deleteById(Long id) {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            Book book = em.find(Book.class, id);
            if (book != null) {
                em.remove(book);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            throw new RuntimeException("Failed to delete book id=" + id + ": " + e.getMessage(), e);
        } finally {
            em.close();
        }
    }

    // ----------------------------------------------------------------
    // COUNT
    // ----------------------------------------------------------------

    /**
     * Returns the total number of books in the library.
     *
     * @return the book count
     */
    public long count() {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            return em.createQuery("SELECT COUNT(b) FROM Book b", Long.class)
                     .getSingleResult();
        } finally {
            em.close();
        }
    }

    /**
     * Returns the number of available books.
     *
     * @return count of books where isAvailable = true
     */
    public long countAvailable() {
        EntityManager em = HibernateUtil.getEntityManagerFactory().createEntityManager();
        try {
            return em.createQuery("SELECT COUNT(b) FROM Book b WHERE b.isAvailable = true", Long.class)
                     .getSingleResult();
        } finally {
            em.close();
        }
    }
}
