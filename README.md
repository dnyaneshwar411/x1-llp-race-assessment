# Community Library

A full-stack library app built with Supabase and plain HTML.

Live link: https://x1-llp-race-assessment-web.vercel.app

## How I Solved the Problem

### Problem 1
1. I read each SQL query step by step.
2. I found a spelling mistake in the rating field (`ratng` instead of `rating`) and noticed tables like `books` were referenced before being created.

### Problem 2
1. I thought about what the reservations feature needed and saw there are many ways to design the schema.
2. I focused on the common fields across all designs: `id`, `book_id`, `member_id`, `status`, `created_at`, `notified_at`.
3. I created [migration_002.sql](migration_002.sql) for the reservations feature.

### Problem 3
1. I built two Supabase Edge Functions. The first (`popular-books`) returns the top books based on how many times each book was loaned.
2. The second (`catalogue`) is a public endpoint to list books with pagination and filters (`limit`, `page`, `query`, `published_year[$gte]`, `published_year[$lte]`), used in [web/index.html](web/index.html).
3. I wrote both functions in TypeScript and deployed them on Supabase with JWT checks disabled.

### Problem 4
1. I used AI to generate [web/index.html](web/index.html) based on the requirements.
2. I gave AI the context and simple cURL requests to generate and implement the fetching logic.
3. I asked AI to implement the UI logic and handle the loading, fetched, and error states.
4. I then refactored the code and making it easier to read and navigate turning it into OOPS.

---

Thanks for the opportunity. Built with so much love.
