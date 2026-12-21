package com.geobus.favorito;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.geobus.usuarios_paradas.UsuarioParada;
import com.geobus.usuarios_paradas.UsuarioParadaId;

@Repository
public interface UsuarioParadaRepository
        extends JpaRepository<UsuarioParada, UsuarioParadaId> {

    List<UsuarioParada> findByIdUsuarioIdAndFavoritoTrue(Integer usuarioId);
}