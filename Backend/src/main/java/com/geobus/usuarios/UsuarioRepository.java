package com.geobus.usuarios;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
<<<<<<< Updated upstream

public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

=======
import org.springframework.stereotype.Repository;

@Repository
public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    boolean existsByCorreoIgnoreCase(String correo);

>>>>>>> Stashed changes
    Optional<Usuario> findByCorreoIgnoreCase(String correo);
}
