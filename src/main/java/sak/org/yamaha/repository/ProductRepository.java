package sak.org.yamaha.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import sak.org.yamaha.model.Product;

public interface ProductRepository extends JpaRepository<Product, Long> {
}
