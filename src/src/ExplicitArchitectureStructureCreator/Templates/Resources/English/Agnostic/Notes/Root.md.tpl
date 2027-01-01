## Language-independent rules

- **Namespaces/modules = folder path.** The structure must "scream" the domain components.
- The first decision is the **stack**: record it in an ADR and immediately configure the checks in `docs/architettura/ENFORCEMENT.md`.
- The **composition root** (where ports and adapters are wired together) belongs at each UI's entry point in `src/UserInterface/`.
- Empty folders contain `.gitkeep`: remove it when adding the first file.
- For a frontend: visual components are **driving adapters** (`src/UserInterface/Website/<App>/`); HTTP calls to
  the backend are **driven adapters** (`src/Infrastructure/Http/<Vendor>/`) behind a Core port.
