# Image Sharing Platform — Oracle SQL Database

Relational database model for an image sharing platform, designed and implemented in Oracle SQL and PL/SQL as part of the **BDD2** course at **Université de Strasbourg** (L3 Informatique, 2024–2025).

## Features

### Schema
- **12 tables** with full relational model (users, images, albums, likes, comments, tags, countries...)
- **58 integrity constraints** (PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, NOT NULL)
- **5 justified indexes** for query optimization

### SQL Queries
- Analytical windowing: `SUM(...) OVER()` to compute percentages relative to global totals
- Chained CTEs with self-join for like deduplication across users
- `FETCH FIRST N ROWS ONLY` (Oracle syntax) for top-N ranking
- Complex filtering: `NOT IN (SELECT ...)` for recommendation logic

### PL/SQL
- **2 stored procedures** with explicit cursors (`OPEN / FETCH / CLOSE`)
- **10 triggers** — including date validation triggers (justified by Oracle's restriction on `SYSDATE` in CHECK constraints)
- Procedure `suggerer_images`: filters out already-liked images per user before suggesting new ones

### Documentation
- Full UML schema with constraints (`schema_uml_contraintes.png`)
- Relational model documentation
- Integrity constraints report

## Project Structure

```
Projet_BDD/
├── sql/                        # SQL scripts (DDL + DML + queries + PL/SQL)
├── schema_uml_contraintes.png  # UML schema
├── modele_relationnel.md       # Relational model
├── contraintes_integrite.md    # Integrity constraints documentation
├── rapport_modelisation.md     # Full modeling report
└── README.md
```

## Schema

![UML Schema](schema_uml_contraintes.png)

## Author

Luka Davitadze — L3 Informatique, Université de Strasbourg
Course: Bases de Données 2 (BDD2), 2024–2025
