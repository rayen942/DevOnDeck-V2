ALTER TABLE developer_profile
    ADD COLUMN github_url VARCHAR(2048),
    ADD COLUMN linkedin_url VARCHAR(2048),
    ADD COLUMN experience_years INTEGER;

CREATE TABLE developer_profile_cv (
    profile_id BIGINT PRIMARY KEY REFERENCES developer_profile(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_data BYTEA NOT NULL,
    uploaded_at TIMESTAMP NOT NULL DEFAULT NOW()
);
