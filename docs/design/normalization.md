# Normalization & Raw Field Mapping — MuseumTrack

**Student:** Cyusa Bruno (ID: 29844) | **Group:** D | **Course:** INSY 8311  
**Source File:** `data/raw/MetObjects_sample_1500.csv` (1,500 rows, 54 columns)

---

## 1. Step-by-Step Normalization (UNF → 1NF → 2NF → 3NF)

Below are 5 real records from `data/raw/MetObjects_sample_1500.csv` (shown alongside the operational attributes needed for MuseumTrack's loan, exhibition, and conservation workflows).

### Unnormalized Form (UNF)
Each raw CSV row mixes artwork attributes, department, classification, medium/tag lists, and operational repeating events (multiple loans, exhibition placements, and conservation checks per artwork).

| Object ID | Object Number | Department | Classification | Title | Object Begin Date | Object End Date | AccessionYear | Medium | Operational Repeating Groups |
|---|---|---|---|---|---|---|---|---|---|
| 24902 | 1984.26a, b | Arms and Armor | Miscellaneous-Badges | Messenger Badge and Shield | 1400 | 1825 | 1984 | Iron, copper, bronze, gold, enamel | [Loans], [Exhibitions], [Checks] |
| 322381 | 5.43 | Ancient West Asian Art | Stone-Cylinder Seals | Cylinder seal | -1500 | -1300 | 1905 | Rock crystal | [Loans], [Exhibitions], [Checks] |
| 471793 | 56.171.137 | The Cloisters | Ceramics | Dish | 1430 | 1470 | 1956 | Tin-glazed earthenware | [Loans], [Exhibitions], [Checks] |
| 51049 | 34.113.12 | Asian Art | Ceramics | 南宋 龍泉窯青瓷罐\|Jar | 960 | 1279 | 1934 | Stoneware with celadon glaze (Longquan ware) | [Loans], [Exhibitions], [Checks] |
| 471290 | 47.101.54 | The Cloisters | Metalwork-Copper alloy | Aquamanile in the Form of a Soldier on Horseback | 1400 | 1450 | 1947 | Copper alloy | [Loans], [Exhibitions], [Checks] |

---

### First Normal Form (1NF)
**Dependency removed (1 sentence):** Removed **repeating groups** of loans, exhibition placements, conservation inspections, and pipe-delimited multi-values so every cell holds a single atomic value and each table has a primary key.

- Artwork core (`artworks_1nf`, PK: `met_object_id`) holds atomic artwork attributes (keeping primary title/artist text trimmed).
- Repeating operational events are separated into atomic rows keyed by `(met_object_id, loan_id)`, `(met_object_id, exhibition_id)`, and `(met_object_id, check_id)`.

| met_object_id | object_number | department_name | classification_name | material_family | max_loan_days | title | begin_year | end_year | accession_year |
|---|---|---|---|---|---|---|---|---|---|
| 24902 | 1984.26a, b | Arms and Armor | Miscellaneous-Badges | Metal & Arms/Armor | 365 | Messenger Badge and Shield | 1400 | 1825 | 1984 |
| 322381 | 5.43 | Ancient West Asian Art | Stone-Cylinder Seals | Stone & Sculpture | 365 | Cylinder seal | -1500 | -1300 | 1905 |
| 471793 | 56.171.137 | The Cloisters | Ceramics | Ceramics & Glass | 365 | Dish | 1430 | 1470 | 1956 |
| 51049 | 34.113.12 | Asian Art | Ceramics | Ceramics & Glass | 365 | Jar | 960 | 1279 | 1934 |
| 471290 | 47.101.54 | The Cloisters | Metalwork-Copper alloy | Metal & Arms/Armor | 365 | Aquamanile in the Form of a Soldier on Horseback | 1400 | 1450 | 1947 |

---

### Second Normal Form (2NF)
**Dependency removed (1 sentence):** Removed **partial dependencies** on composite keys—such as exhibition title/dates depending only on `exhibition_id` and artwork title/status depending only on `artwork_id`—by moving them into their own entity tables (`exhibitions`, `artworks`, `loans`, `conservation_checks`) and leaving only `display_start` and `display_end` in the `exhibition_artworks` junction table.

- `exhibitions` (PK: `exhibition_id`): `title`, `gallery_room`, `start_date`, `end_date`
- `exhibition_artworks` (PK: `(exhibition_id, artwork_id)`): `display_start`, `display_end`
- `artworks` (PK: `artwork_id`, UK: `met_object_id`), `loans` (PK: `loan_id`), `conservation_checks` (PK: `check_id`)

---

### Third Normal Form (3NF)
**Dependency removed (1 sentence):** Removed **transitive dependencies** where non-key attributes depended on other non-key attributes—specifically `department_name` (moved to `departments`), `material_family` and `max_loan_days` depending on `classification_name` (moved to `classifications`), and `institution_name`/`country`/`is_accredited` depending on `borrower_id` (moved to `borrowers`)—plus added `audit_log` for BR-10.

**Resulting 9 Normalized 3NF Tables:**
1. **`departments`** (`department_id`, `department_name`)
2. **`classifications`** (`classification_id`, `classification_name`, `material_family`, `max_loan_days`)
3. **`artworks`** (`artwork_id`, `met_object_id`, `object_number`, `title`, `artist_name`, `object_begin_date`, `object_end_date`, `accession_year`, `medium`, `dimensions`, `credit_line`, `status`, `quarantine_until`, `department_id`, `classification_id`)
4. **`exhibitions`** (`exhibition_id`, `title`, `gallery_room`, `start_date`, `end_date`)
5. **`exhibition_artworks`** (`exhibition_id`, `artwork_id`, `display_start`, `display_end`)
6. **`borrowers`** (`borrower_id`, `institution_name`, `country`, `contact_email`, `is_accredited`)
7. **`loans`** (`loan_id`, `artwork_id`, `borrower_id`, `start_date`, `end_date`, `return_date`, `duration_days`, `status`, `renewal_count`)
8. **`conservation_checks`** (`check_id`, `artwork_id`, `check_date`, `inspector_name`, `result`, `notes`)
9. **`audit_log`** (`log_id`, `table_name`, `record_id`, `action`, `old_value`, `new_value`, `apex_user`, `changed_at`)

**Sample 3NF Rows (`departments`, `classifications`, `artworks`):**

| department_id | department_name |
|---|---|
| 1 | Arms and Armor |
| 2 | Ancient West Asian Art |
| 3 | The Cloisters |
| 4 | Asian Art |

| classification_id | classification_name | material_family | max_loan_days |
|---|---|---|---|
| 1 | Miscellaneous-Badges | Metal & Arms/Armor | 365 |
| 2 | Stone-Cylinder Seals | Stone & Sculpture | 365 |
| 3 | Ceramics | Ceramics & Glass | 365 |
| 4 | Metalwork-Copper alloy | Metal & Arms/Armor | 365 |

| artwork_id | met_object_id | department_id | classification_id | title | status |
|---|---|---|---|---|---|
| 1 | 24902 | 1 | 1 | Messenger Badge and Shield | AVAILABLE |
| 2 | 322381 | 2 | 2 | Cylinder seal | AVAILABLE |
| 3 | 471793 | 3 | 3 | Dish | AVAILABLE |
| 4 | 51049 | 4 | 3 | Jar | AVAILABLE |
| 5 | 471290 | 3 | 4 | Aquamanile in the Form of a Soldier on Horseback | AVAILABLE |

---

## 2. Complete Raw-to-Target Field Mapping (All 54 CSV Columns)

| # | Raw CSV Column | Target Table | Target Column | Phase IV Conversion / Drop Reason |
|---|---|---|---|---|
| 1 | `Object Number` | `artworks` | `object_number` | `TRIM()` whitespace; keep text |
| 2 | `Is Highlight` | *(Dropped)* | — | Met web flag not needed for loan/conservation rules |
| 3 | `Is Timeline Work` | *(Dropped)* | — | Met web flag not needed for loan/conservation rules |
| 4 | `Is Public Domain` | *(Dropped)* | — | Used as filter (`TRUE`) during sampling; constant across all 1,500 rows |
| 5 | `Object ID` | `artworks` | `met_object_id` | Convert text to integer; enforce UNIQUE |
| 6 | `Gallery Number` | *(Dropped)* | — | Met internal gallery ID; MuseumTrack uses `exhibitions.gallery_room` |
| 7 | `Department` | `departments` | `department_name` | `TRIM()` and deduplicate into 15 parent rows |
| 8 | `AccessionYear` | `artworks` | `accession_year` | `TRIM()`, convert text to integer, map 7 blanks to `NULL` |
| 9 | `Object Name` | *(Dropped)* | — | Redundant with `Title` and `Classification` |
| 10 | `Title` | `artworks` | `title` | `TRIM()`, normalize `\|` bilingual titles, size to fit 421+ chars |
| 11 | `Culture` | *(Dropped)* | — | 552 blanks (36.8%); not required for loan governance |
| 12 | `Period` | *(Dropped)* | — | 1,199 blanks (79.9%); too sparse for operational rules |
| 13 | `Dynasty` | *(Dropped)* | — | Sparse historical field outside MuseumTrack scope |
| 14 | `Reign` | *(Dropped)* | — | Sparse historical field outside MuseumTrack scope |
| 15 | `Portfolio` | *(Dropped)* | — | Print-series metadata outside loan/conservation scope |
| 16 | `Constituent ID` | *(Dropped)* | — | Met internal artist ID; not needed operationally |
| 17 | `Artist Role` | *(Dropped)* | — | Artist attribution metadata outside loan scope |
| 18 | `Artist Prefix` | *(Dropped)* | — | Artist attribution metadata outside loan scope |
| 19 | `Artist Display Name` | `artworks` | `artist_name` | `TRIM()`; keep primary artist or truncated list; blanks → `NULL` |
| 20 | `Artist Display Bio` | *(Dropped)* | — | Biographical text not needed for loan rules |
| 21 | `Artist Suffix` | *(Dropped)* | — | Attribution suffix not needed |
| 22 | `Artist Alpha Sort` | *(Dropped)* | — | Duplicate of `Artist Display Name` in sort order |
| 23 | `Artist Nationality` | *(Dropped)* | — | Not used in booking or conservation logic |
| 24 | `Artist Begin Date` | *(Dropped)* | — | Artist lifespan not needed |
| 25 | `Artist End Date` | *(Dropped)* | — | Artist lifespan not needed |
| 26 | `Artist Gender` | *(Dropped)* | — | Not used in museum loan governance |
| 27 | `Artist ULAN URL` | *(Dropped)* | — | External authority URI outside database scope |
| 28 | `Artist Wikidata URL` | *(Dropped)* | — | External authority URI outside database scope |
| 29 | `Object Date` | *(Dropped)* | — | 1,329 free-text strings (e.g., "ca. 1865"); replaced by numeric Begin/End years |
| 30 | `Object Begin Date` | `artworks` | `object_begin_date` | Convert text to signed integer (supports 216 negative BCE years) |
| 31 | `Object End Date` | `artworks` | `object_end_date` | Convert text to signed integer |
| 32 | `Medium` | `artworks` | `medium` | `TRIM()` whitespace; size to fit 362+ chars |
| 33 | `Dimensions` | `artworks` | `dimensions` | `TRIM()`; map 98 blanks to `NULL` |
| 34 | `Credit Line` | `artworks` | `credit_line` | `TRIM()` whitespace; size to fit 263+ chars |
| 35–45 | `Geography Type`, `City`, `State`, `County`, `Country`, `Region`, `Subregion`, `Locale`, `Locus`, `Excavation`, `River` | *(Dropped)* | — | 11 archaeological/provenance geography columns mostly blank and outside loan/exhibition scope |
| 46 | `Classification` | `classifications` | `classification_name` | `TRIM()`, deduplicate 235 values, map to `material_family` & `max_loan_days` (90/365) |
| 47 | `Rights and Reproduction` | *(Dropped)* | — | Constant CC0/public-domain status across sample |
| 48 | `Link Resource` | *(Dropped)* | — | External Met URL not required in relational tables |
| 49 | `Object Wikidata URL` | *(Dropped)* | — | External URI outside database scope |
| 50 | `Metadata Date` | *(Dropped)* | — | Met export timestamp; MuseumTrack tracks its own `audit_log` |
| 51 | `Repository` | *(Dropped)* | — | Constant ("Metropolitan Museum of Art, New York, NY") |
| 52–54 | `Tags`, `Tags AAT URL`, `Tags Wikidata URL` | *(Dropped)* | — | 751 blanks (50.1%); subject tags/URIs not used in loan or conservation rules |
