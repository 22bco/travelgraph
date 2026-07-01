# Diagramas (Mermaid)

Estos diagramas son para **visualizar y discutir** el modelo rápidamente y para
incrustar en el informe. Recuerda que el enunciado exige que el diagrama
**oficial** se haga en **StarUML** (ver `../uml/README.md`); estos Mermaid son
apoyo y se ven muy bien en la presentación.

| Archivo | Qué muestra |
|---------|-------------|
| `conceptual.mmd` / `.png` | Modelo conceptual completo (10 clases + clase de asociación) |
| `conceptual_colores.mmd` / `.png` | Versión simplificada **coloreada por modelo**: 🔵 grafos · 🟢 documental · 🟠 relacional |
| `relacional.mmd` / `.png` | Esquema relacional como diagrama de clases (tablas + PK/FK) |
| `grafo_modelo.mmd` / `.png` | Ilustra el grafo **formal** `grafos/grafo_seed.cypher` (continente→países→ciudades + rutas) |

## Re-renderizar a imagen

```bash
cd diagramas
npx -y @mermaid-js/mermaid-cli -i conceptual_colores.mmd -o conceptual_colores.png -b white -s 2
```

## Ver/editar online (sin instalar nada)

Pegar el contenido de cualquier `.mmd` en https://mermaid.live para editarlo y
exportar PNG/SVG.

## Código de colores (diagrama `conceptual_colores`)

- 🔵 **Azul — Grafos (Neo4j):** Continente, Pais, Ciudad, Ruta
- 🟢 **Verde — Documental (Mongo):** LugarTuristico, Itinerario
- 🟠 **Naranjo — Relacional:** Usuario, Resena, Categoria, MedioTransporte
