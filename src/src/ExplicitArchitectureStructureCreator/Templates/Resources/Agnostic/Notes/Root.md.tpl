## Regole indipendenti dal linguaggio

- **Namespace/moduli = percorso delle cartelle.** La struttura deve "urlare" i componenti di dominio.
- La prima decisione da prendere è lo **stack**: registrala in un ADR e configura subito i controlli di `docs/architettura/ENFORCEMENT.md`.
- Il **composition root** (dove si collegano port e adapter) sta nel punto d'avvio di ogni UI in `src/UserInterface/`.
- Le cartelle vuote contengono un `.gitkeep`: eliminalo quando aggiungi il primo file.
- Per un frontend: i componenti visuali sono **driving adapter** (`src/UserInterface/Website/<App>/`), le chiamate HTTP verso
  il backend sono **driven adapter** (`src/Infrastructure/Http/<Vendor>/`) dietro una port del Core.