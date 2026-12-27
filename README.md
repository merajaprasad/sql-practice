# SQL Practice Workbook (MySQL)

A hands-on SQL workbook built from class notes. Each topic has:

- 📘 **Theory**: the concept, explained simply
- ❓ **Practice questions**: try writing the query yourself first
- ✅ **Hidden answers**: click **"Show answer"** to see the query **and its real output**
- ⚠️ **Common mistakes**: real MySQL errors and how to fix them
- 🏋️ **Try it yourself**: extra questions without answers

Every answer in these files was run against MySQL, and the outputs shown are the real results.

---

## How to use

1. **Set up once:** follow [00 · Setup](00-setup.md). It's basically: run [`setup.sql`](setup.sql) in MySQL.
2. Open the files **in order** (each one builds on the previous).
3. For each question: **write your query first** → run it → then click **Show answer** to compare.
4. Broke the data? Run `setup.sql` again to reset everything.

> 💡 Your query doesn't have to match the answer word for word. If it returns the same result, it's correct. SQL usually has more than one right answer.

---

## Topics

| # | File | What you'll learn |
|---|------|-------------------|
| 00 | [Setup](00-setup.md) | Install, run `setup.sql`, meet the tables |
| 01 | [Database Basics](01-database-basics.md) | Relational databases, tables, CRUD, primary key, data types |
| 02 | [Create, Insert, Update, Delete](02-create-insert-update-delete.md) | `CREATE TABLE`, `INSERT`, `ALTER`, `UPDATE`, `DELETE`, safe update mode |
| 03 | [SELECT & Filtering](03-select-and-filtering.md) | `WHERE`, `AND`/`OR`, `LIKE`, `BETWEEN`, `IN`, `IS NULL`, `ORDER BY`, `LIMIT` |
| 04 | [Functions](04-functions.md) | `UPPER`, `TRIM`, `CONCAT`, `YEAR`, `DATEDIFF`, `DATE_SUB`, `ROUND`, `GREATEST`, `CAST`/`DECIMAL` |
| 05 | [Aggregation & GROUP BY](05-aggregation-group-by.md) | `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`, `GROUP BY`, `HAVING`, query order |
| 06 | [Joins](06-joins.md) | Inner, left, right, full (via `UNION`), self and cross joins; multi-table joins; join traps |
| 07 | [CASE & NULL Handling](07-case-and-null-handling.md) | `CASE WHEN`, conditional counting, `COALESCE`, `NULLIF`, NULL logic |
| 08 | [Subqueries](08-subqueries.md) | Scalar, list (`IN`), derived tables, correlated subqueries, the `NOT IN` + NULL trap |
| 09 | [Window Functions](09-window-functions.md) | `OVER`, `PARTITION BY`, `ROW_NUMBER`, `RANK`, `DENSE_RANK`, top-N per group |
| 10 | [CTEs, Views & Indexes](10-cte-views-indexes.md) | `WITH`, chained CTEs, `CREATE VIEW`, `CREATE INDEX`, reading `EXPLAIN` |

---

## Requirements
- **MySQL 8.0+** (window functions and CTEs need version 8)
- Any SQL client: MySQL Workbench, the `mysql` terminal client, DBeaver, etc.

## Databases used
| Database | Used by | Notes |
|----------|---------|-------|
| `sql_practice` | files 00, 01, 03–10 | created by `setup.sql` |
| `sql_sandbox` | file 02 only | a playground for CREATE/INSERT/UPDATE/DELETE. Delete it anytime with `DROP DATABASE sql_sandbox;` |

## Files
```
sql-practice/
├── README.md                          ← you are here
├── setup.sql                          ← run once: creates sql_practice with all data
├── 00-setup.md
├── 01-database-basics.md
├── 02-create-insert-update-delete.md
├── 03-select-and-filtering.md
├── 04-functions.md
├── 05-aggregation-group-by.md
├── 06-joins.md
├── 07-case-and-null-handling.md
├── 08-subqueries.md
├── 09-window-functions.md
└── 10-cte-views-indexes.md
```

> 📝 The hidden answers use HTML `<details>` tags. They work on GitHub, GitLab, VS Code's Markdown preview, Obsidian and most Markdown viewers.
