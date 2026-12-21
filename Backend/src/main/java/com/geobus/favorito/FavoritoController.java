package com.geobus.favorito;

import java.util.List;
import java.util.Map;
import java.util.Objects;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.geobus.linea.LineaRepository;
import com.geobus.paradas.Parada;
import com.geobus.paradas.ParadaLinea;
import com.geobus.paradas.ParadaLineaRepository;
import com.geobus.paradas.ParadaRepository;
import com.geobus.usuarios_paradas.UsuarioParada;
import com.geobus.usuarios_paradas.UsuarioParadaId;

@RestController
@RequestMapping("/api/favoritos")
@CrossOrigin(origins = "*")
public class FavoritoController {

    public record FavoritoRequest(boolean favorito) {
    }

    public record FavoritoParadaResponse(
            Integer paradaId,
            Integer codigoCtmas,
            String nombre,
            List<String> lineas,
            boolean favorito
    ) {
    }

    private final UsuarioParadaRepository usuarioParadaRepository;
    private final ParadaRepository paradaRepository;
    private final ParadaLineaRepository paradaLineaRepository;
    private final LineaRepository lineaRepository;

    public FavoritoController(
            UsuarioParadaRepository usuarioParadaRepository,
            ParadaRepository paradaRepository,
            ParadaLineaRepository paradaLineaRepository,
            LineaRepository lineaRepository) {
        this.usuarioParadaRepository = usuarioParadaRepository;
        this.paradaRepository = paradaRepository;
        this.paradaLineaRepository = paradaLineaRepository;
        this.lineaRepository = lineaRepository;
    }

    @GetMapping("/{usuarioId}")
    public List<FavoritoParadaResponse> listarFavoritos(@PathVariable Integer usuarioId) {
        Map<Integer, String> nombresLineas = lineaRepository.findAll()
                .stream()
                .collect(java.util.stream.Collectors.toMap(
                        linea -> linea.getId(),
                        linea -> linea.getNombre()
                ));

        return usuarioParadaRepository.findByIdUsuarioIdAndFavoritoTrue(usuarioId)
                .stream()
                .map(rel -> {
                    Parada parada = paradaRepository.findById(rel.getId().getParadaId()).orElse(null);
                    if (parada == null) {
                        return null;
                    }
                    List<String> lineas = paradaLineaRepository.findByParadaId(parada.getId())
                            .stream()
                            .map(ParadaLinea::getLineaId)
                            .map(nombresLineas::get)
                            .filter(Objects::nonNull)
                            .distinct()
                            .toList();

                    return new FavoritoParadaResponse(
                            parada.getId(),
                            parada.getCodigoCtmas(),
                            parada.getNombre(),
                            lineas,
                            rel.isFavorito()
                    );
                })
                .filter(Objects::nonNull)
                .toList();
    }

    @PutMapping("/{usuarioId}/paradas/{paradaId}")
    public ResponseEntity<FavoritoParadaResponse> actualizarFavorito(
            @PathVariable Integer usuarioId,
            @PathVariable Integer paradaId,
            @RequestBody FavoritoRequest body) {

        Parada parada = paradaRepository.findById(paradaId).orElse(null);
        if (parada == null) {
            return ResponseEntity.notFound().build();
        }

        UsuarioParadaId id = new UsuarioParadaId(usuarioId, paradaId);
        UsuarioParada registro = usuarioParadaRepository.findById(id)
                .orElseGet(() -> new UsuarioParada(usuarioId, paradaId, body.favorito()));

        registro.setFavorito(body.favorito());
        UsuarioParada guardado = usuarioParadaRepository.save(registro);

        Map<Integer, String> nombresLineas = lineaRepository.findAll()
                .stream()
                .collect(java.util.stream.Collectors.toMap(
                        linea -> linea.getId(),
                        linea -> linea.getNombre()
                ));

        List<String> lineas = paradaLineaRepository.findByParadaId(parada.getId())
                .stream()
                .map(ParadaLinea::getLineaId)
                .map(nombresLineas::get)
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        return ResponseEntity.ok(new FavoritoParadaResponse(
                parada.getId(),
                parada.getCodigoCtmas(),
                parada.getNombre(),
                lineas,
                guardado.isFavorito()
        ));
    }
}