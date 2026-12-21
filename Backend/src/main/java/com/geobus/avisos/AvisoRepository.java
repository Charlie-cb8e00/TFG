package com.geobus.avisos;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AvisoRepository extends JpaRepository<Aviso, Long> {

    List<Aviso> findAllByUsuarioIdOrderByHoraAsc(Long usuarioId);

    Optional<Aviso> findByIdAndUsuarioId(Long id, Long usuarioId);
}
