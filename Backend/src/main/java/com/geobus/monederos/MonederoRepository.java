package com.geobus.monederos;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface MonederoRepository extends JpaRepository<Monedero, Long> {

    List<Monedero> findByUsuarioIdOrderByIdAsc(Long usuarioId);
}