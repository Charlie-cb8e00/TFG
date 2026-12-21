package com.geobus.monederos;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

@RestController
@RequestMapping("/api/monederos")
@CrossOrigin(origins = "*")
public class MonederoController {

    private static final Set<String> TIPOS_VALIDOS = Set.of(
            "bancaria", "credito", "estudiante", "transporte"
    );

    public record CrearMonederoRequest(
            @NotBlank String nombre,
            @NotBlank String tipoTarjeta,
            @NotNull @DecimalMin("0.0") BigDecimal saldo,
            @NotNull Long usuarioId
    ) {
    }

    private final MonederoRepository monederoRepository;

    public MonederoController(MonederoRepository monederoRepository) {
        this.monederoRepository = monederoRepository;
    }

    @GetMapping("/usuario/{usuarioId}")
    public List<Monedero> listarPorUsuario(@PathVariable Long usuarioId) {
        return monederoRepository.findByUsuarioIdOrderByIdAsc(usuarioId);
    }

    @PostMapping
    public ResponseEntity<?> crear(@Valid @RequestBody CrearMonederoRequest request) {
        String tipoNormalizado = request.tipoTarjeta().trim().toLowerCase();
        if (!TIPOS_VALIDOS.contains(tipoNormalizado)) {
            return ResponseEntity.badRequest()
                    .body("tipoTarjeta no válido. Valores permitidos: bancaria, credito, estudiante, transporte");
        }

        Monedero nuevo = new Monedero(
                request.nombre().trim(),
                tipoNormalizado,
                request.saldo(),
                request.usuarioId()
        );
        Monedero guardado = monederoRepository.save(nuevo);
        return ResponseEntity.status(HttpStatus.CREATED).body(guardado);
    }
}