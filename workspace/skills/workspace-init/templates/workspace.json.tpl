{
  "version": 1,
  "name": "meuproduto-workspace",
  "project": "meuproduto",
  "parent": "..",
  "repos": [
    {
      "alias": "api",
      "name": "meuproduto-api",
      "path": "../meuproduto-api",
      "remote": "https://github.com/org/meuproduto-api.git",
      "base": "main",
      "purpose": "uma frase: para que serve e quem usa",
      "detect": {
        "role": "backend",
        "languages": ["Java"],
        "frameworks": ["Spring Boot"],
        "description": "",
        "projects": [
          {
            "path": ".",
            "kind": "java",
            "tool": "maven",
            "frameworks": ["Spring Boot"],
            "fast": ["./mvnw -B -q test"],
            "full": ["./mvnw -B verify"],
            "ports": [8080],
            "run": ["./mvnw spring-boot:run"],
            "install": "./mvnw -B -q -DskipTests dependency:go-offline",
            "ids": [],
            "deps": [],
            "description": "",
            "monorepo": false,
            "library": false
          }
        ],
        "ports": [{ "port": 8080, "source": "application.yml" }],
        "env_files": [".env.example"],
        "env_keys": ["DATABASE_URL"],
        "docker": { "dockerfiles": [], "compose_services": [], "compose_contexts": [] },
        "ci": [],
        "api_specs": [],
        "proto_files": 0,
        "deploy": [],
        "agent_docs": [],
        "files": 0
      }
    }
  ],
  "relations": [
    { "from": "ui", "to": "api", "kind": "http", "detail": "consome a API via `VITE_API_URL`", "inferred": true }
  ]
}
