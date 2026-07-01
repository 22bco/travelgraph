#!/usr/bin/env python3
"""Carga un archivo .cypher en una base Neo4j vía bolt (sirve para Neo4j Desktop).

Uso:
  python3 grafos/cargar.py <password> [archivo.cypher] [uri] [usuario]

Ejemplos:
  python3 grafos/cargar.py miClave123
  python3 grafos/cargar.py miClave123 grafos/latam_combinado.cypher
  python3 grafos/cargar.py miClave123 grafos/grafo_seed.cypher bolt://localhost:7687 neo4j
"""
import sys, os, re
from neo4j import GraphDatabase

BASE = os.path.dirname(os.path.abspath(__file__))

def main():
    if len(sys.argv) < 2:
        print("Falta la contraseña. Uso: python3 grafos/cargar.py <password> [archivo.cypher]")
        sys.exit(1)
    password = sys.argv[1]
    archivo  = sys.argv[2] if len(sys.argv) > 2 else os.path.join(BASE, 'grafo_seed.cypher')
    uri      = sys.argv[3] if len(sys.argv) > 3 else 'bolt://localhost:7687'
    usuario  = sys.argv[4] if len(sys.argv) > 4 else 'neo4j'

    if not os.path.isabs(archivo):
        archivo = os.path.join(os.getcwd(), archivo)
    with open(archivo, encoding='utf-8') as f:
        texto = f.read()

    # Quitar comentarios de línea (// ...) y separar por ';'
    sin_comentarios = "\n".join(re.sub(r'//.*$', '', ln) for ln in texto.splitlines())
    statements = [s.strip() for s in sin_comentarios.split(';') if s.strip()]

    print(f"Conectando a {uri} como {usuario} …")
    driver = GraphDatabase.driver(uri, auth=(usuario, password))
    driver.verify_connectivity()
    ok, err = 0, 0
    with driver.session() as session:
        for i, st in enumerate(statements, 1):
            try:
                session.run(st)
                ok += 1
            except Exception as e:
                err += 1
                print(f"  ✗ statement {i}: {str(e).splitlines()[0]}")
        # resumen
        res = session.run("MATCH (n) RETURN labels(n)[0] AS tipo, count(*) AS n ORDER BY n DESC")
        print(f"\n{ok} statements OK, {err} con error.")
        print("Nodos cargados:")
        for r in res:
            print(f"  {r['tipo']:12} {r['n']}")
    driver.close()
    print(f"\nListo. Archivo: {os.path.basename(archivo)}")

if __name__ == '__main__':
    main()
