# Product Review Sentiment Dashboard: Backend

REST API for the Product Review Sentiment Dashboard. It stores products and reviews, classifies every review with a lexicon-based sentiment analyzer written in Java, breaks opinions down by aspect, and serves the data to the dashboard. It also handles login (JWT), CSV bulk import and PDF/CSV reports.

**Stack:** Java, Spring Boot 4, Spring Data JPA (Hibernate), Spring Security (JWT, BCrypt), MySQL 8, OpenPDF, Maven

**Related repository:** [Frontend (React dashboard, with screenshots)](https://github.com/hargunbir002/sentiment-dashboard-frontend)

## What it does

| Area | What it does |
|---|---|
| Authentication | Register and login with BCrypt-hashed passwords and stateless JWT |
| Sentiment analysis | Label (positive, neutral, negative), score, confidence, keywords, negation handling |
| Aspect-based analysis | Sentiment per aspect (battery, sound, price, delivery, comfort, quality, durability, design) |
| Reviews | Add, delete, search, filter by sentiment or product, sort |
| CSV upload | Bulk import with per-row validation, row-level error report, missing products created automatically |
| Analytics | Distribution, monthly trend, product-wise sentiment, rating vs sentiment, keywords |
| Product comparison | Summary per product and side-by-side comparison |
| Reports | CSV export and PDF summary report |

## Architecture

```
React (Vite)  --HTTP/JSON + Bearer JWT-->  Spring Boot REST API  --JPA-->  MySQL
                                             |-- controller   (REST endpoints)
                                             |-- service      (SentimentService, AspectService, JwtService, CsvParser)
                                             |-- repository   (Spring Data JPA)
                                             |-- entity       (User, Product, Review, SentimentResult)
                                             |-- config       (SecurityConfig, JwtAuthFilter)
```

Database tables: `users`, `products`, `reviews`, `sentiment_results`.

## How sentiment is calculated

1. Lowercase and tokenize the review; remove stop-words.
2. Count words found in the positive and negative lexicons. A negator ("not", "never", ...) directly before a sentiment word flips its polarity.
3. `score = (positive - negative) / tokens`
4. `confidence = |positive - negative| / (positive + negative)` (0 when no sentiment words are found)
5. Label is POSITIVE if positive > negative, NEGATIVE if negative > positive, otherwise NEUTRAL.

**Aspect-based analysis** splits a review into clauses (on punctuation and words like *but*, *however*, *and*), finds which aspect each clause mentions, scores that clause, and aggregates per aspect. Example: "Battery life is great but delivery was late" gives Battery = positive, Delivery = negative.

## API overview

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/api/auth/register`, `/api/auth/login` | Create account / get JWT (public) |
| GET | `/api/products`, `/api/products/{id}/summary`, `/api/products/compare?ids=1,2` | Products and comparison |
| POST | `/api/reviews` | Add a review (analyzed on save) |
| GET | `/api/reviews/details?search=&sentiment=&productId=&sort=` | Search / filter / sort |
| DELETE | `/api/reviews/{id}` | Delete a review |
| POST | `/api/reviews/upload` | CSV bulk import (multipart: `file`, optional `productId`) |
| GET | `/api/analytics/summary`, `sentiment-distribution`, `trend`, `product-sentiment`, `rating-vs-sentiment`, `keywords`, `aspects` | Dashboard data |
| GET | `/api/reports/reviews.csv`, `/api/reports/summary.pdf` | Exports |

All endpoints except `/api/auth/**` require `Authorization: Bearer <token>`.

## Getting started

**Prerequisites:** JDK 17 or newer (developed on JDK 25), MySQL 8, IntelliJ IDEA or any IDE with Maven. Maven itself is optional because the project includes the Maven wrapper (`mvnw`).

### 1. Clone

```bash
git clone https://github.com/hargunbir002/sentiment-dashboard-backend.git
cd sentiment-dashboard-backend
```

### 2. Create the database

Hibernate runs in `validate` mode, so the tables must exist before the app starts. Run the schema script (it creates the `sentiment_dashboard` database, the tables and two sample products):

```bash
mysql -u root -p < docs/schema.sql
```

### 3. Configure the application

The real `application.properties` is **not** in this repository, because it holds passwords. Create it from the example:

1. Copy `src/main/resources/application.properties.example` to `src/main/resources/application.properties`.
2. Set your MySQL password in `spring.datasource.password`.
3. Set `app.jwt.secret` to your own secret. **It must be a Base64 string of at least 32 bytes (44 characters or more).** Plain text with characters such as `-` or `_` makes the app fail at start-up with `Illegal base64 character`.

To generate a valid secret in PowerShell:

```powershell
$b = New-Object byte[] 48
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
[Convert]::ToBase64String($b)
```

On Linux or macOS: `openssl rand -base64 48`

Paste the output after `app.jwt.secret=`.

### 4. Run

```bash
./mvnw spring-boot:run
```

On Windows PowerShell use `.\mvnw spring-boot:run`, or run `SentimentDashboardApplication` from IntelliJ. The API starts on http://localhost:8080. When you see `Started SentimentDashboardApplication`, it is ready.

### 5. Start the frontend

Follow the README of the [frontend repository](https://github.com/hargunbir002/sentiment-dashboard-frontend), register an account and start adding reviews.

## CSV import format

```
product,review_text,rating,reviewer_name
Wireless Headphones,"Battery life is great, but delivery was late",4,Aman
```

Required: `review_text`, `rating` (1-5). Optional: `reviewer_name`, `product` (exact product name; otherwise choose a default product in the UI). Up to 1000 rows per upload.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Illegal base64 character` at start-up | `app.jwt.secret` is not valid Base64. Generate one as shown above. |
| `Schema-validation: missing table` or `missing column` | Run `docs/schema.sql`, or update your tables to match it. |
| `Access denied for user 'root'` | The MySQL password in `application.properties` is wrong. |
| `Could not resolve placeholder 'app.jwt.secret'` | `application.properties` is missing the JWT lines. Copy them from the `.example` file. |
| Frontend shows "Could not reach the server" | The backend is not running, or the frontend runs on a port other than the one allowed in the CORS settings. |

## Known limitations and next steps

- Lexicon-based analysis cannot detect sarcasm or slang; a trained model (or an LLM API) would improve accuracy.
- JWT is stored in `localStorage`; an httpOnly cookie would be safer against XSS.
- No role-based access control yet, and reviews are shared across all users.
- Automated tests (JUnit for the analyzers, API tests) still to be added.
