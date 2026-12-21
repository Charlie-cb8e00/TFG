package com.geobus.avisos;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.geobus.paradas.ParadaRepository;

@Service
public class AvisoService {

    private final AvisoRepository avisoRepository;
    private final ParadaRepository paradaRepository;

    public AvisoService(AvisoRepository avisoRepository, ParadaRepository paradaRepository) {
        this.avisoRepository = avisoRepository;
        this.paradaRepository = paradaRepository;
    }

    @Transactional(readOnly = true)
    public List<AvisoResponse> listar(Long usuarioId) {
        return avisoRepository.findAllByUsuarioIdOrderByHoraAsc(usuarioId).stream()
                .map(AvisoResponse::from)
                .toList();
    }

    @Transactional
    public Optional<AvisoResponse> crear(Long usuarioId, AvisoRequest request) {
        if (!paradaRepository.existsById(request.paradaId())) {
            return Optional.empty();
        }

        Aviso aviso = avisoRepository.save(
                new Aviso(request.nombre().trim(), request.hora(), usuarioId, request.paradaId()));
        return Optional.of(AvisoResponse.from(aviso));
    }

    @Transactional
    public Optional<AvisoResponse> actualizar(Long usuarioId, Long avisoId, AvisoRequest request) {
        Optional<Aviso> avisoEncontrado = avisoRepository.findByIdAndUsuarioId(avisoId, usuarioId);
        if (avisoEncontrado.isEmpty() || !paradaRepository.existsById(request.paradaId())) {
            return Optional.empty();
        }

        Aviso aviso = avisoEncontrado.get();
        aviso.actualizar(request.nombre().trim(), request.hora(), request.paradaId());
        return Optional.of(AvisoResponse.from(avisoRepository.save(aviso)));
    }

    @Transactional
    public boolean eliminar(Long usuarioId, Long avisoId) {
        Optional<Aviso> aviso = avisoRepository.findByIdAndUsuarioId(avisoId, usuarioId);
        if (aviso.isEmpty()) {
            return false;
        }

        avisoRepository.delete(aviso.get());
        return true;
    }
}
