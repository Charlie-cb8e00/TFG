package com.geobus.avisos;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.geobus.paradas.Parada;
import com.geobus.paradas.ParadaRepository;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

@RestController
@RequestMapping("/api/avisos")
@CrossOrigin(origins = "*")
public class AvisoController {

    public record AvisoRequest(
            @NotBlank String nombre,
            @Min(1) @Max(120) int tiempo,
            @NotNull Long usuarioId,
            @NotNull Long paradaId
    ) {
    }

    public record AvisoResponse(
            Long id,
            String nombre,
            int tiempo,
            Long usuarioId,
            Long paradaId,
            String nombreParada
    ) {
    }

    private final AvisoRepository avisoRepository;
    private final ParadaRepository paradaRepository;

    public AvisoController(AvisoRepository avisoRepository, ParadaRepository paradaRepository) {
        this.avisoRepository = avisoRepository;
        this.paradaRepository = paradaRepository;
    }

    @GetMapping("/usuario/{usuarioId}")
    public List<AvisoResponse> listarPorUsuario(@PathVariable Long usuarioId) {
        Map<Integer, String> nombresParadas = paradaRepository.findAll()
                .stream()
                .collect(Collectors.toMap(Parada::getId, Parada::getNombre));

        return avisoRepository.findByUsuarioIdOrderByIdAsc(usuarioId)
                .stream()
                .map(aviso -> toResponse(aviso, nombresParadas))
                .toList();
    }

    @PostMapping
    public ResponseEntity<AvisoResponse> crear(@Valid @RequestBody AvisoRequest request) {
        Aviso guardado = avisoRepository.save(
                new Aviso(
                        request.nombre().trim(),
                        request.tiempo(),
                        request.usuarioId(),
                        request.paradaId()
                )
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(toResponse(guardado, Map.of()));
    }

    @PutMapping("/{id}")
    public ResponseEntity<AvisoResponse> actualizar(
            @PathVariable Long id,
            @Valid @RequestBody AvisoRequest request) {

        Aviso existente = avisoRepository.findById(id).orElse(null);
        if (existente == null) {
            return ResponseEntity.notFound().build();
        }

        Aviso actualizado = new Aviso(
                request.nombre().trim(),
                request.tiempo(),
                request.usuarioId(),
                request.paradaId()
        );
        // Si no quieres recrear la instancia, añade setNombre/setTiempo/setParadaId en Aviso.
        try {
            var campoId = Aviso.class.getDeclaredField("id");
            campoId.setAccessible(true);
            campoId.set(actualizado, existente.getId());
        } catch (ReflectiveOperationException e) {
            return ResponseEntity.internalServerError().build();
        }

        return ResponseEntity.ok(toResponse(avisoRepository.save(actualizado), Map.of()));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> eliminar(@PathVariable Long id) {
        if (!avisoRepository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        avisoRepository.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    private AvisoResponse toResponse(Aviso aviso, Map<Integer, String> nombresParadas) {
        Integer paradaKey = aviso.getParadaId() != null ? aviso.getParadaId().intValue() : null;
        String nombreParada = paradaKey != null
                ? nombresParadas.getOrDefault(paradaKey, "Parada " + aviso.getParadaId())
                : "Parada";

        return new AvisoResponse(
                aviso.getId(),
                aviso.getNombre(),
                aviso.getTiempo(),
                aviso.getUsuarioId(),
                aviso.getParadaId(),
                nombreParada
        );
    }
}