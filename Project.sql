-- AI-Based Interview Preparation System
-- Database Systems Project by Mansab Ali
-- PostgreSQL

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    password VARCHAR(100),
    role VARCHAR(20)
);

CREATE TABLE job_roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(100),
    description TEXT
);

CREATE TABLE questions (
    question_id SERIAL PRIMARY KEY,
    role_id INT REFERENCES job_roles(role_id),
    question_text TEXT,
    difficulty VARCHAR(20),
    category VARCHAR(50)
);

CREATE TABLE interview_sessions (
    session_id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(user_id),
    role_id INT REFERENCES job_roles(role_id),
    total_score INT,
    status VARCHAR(20),
    session_date DATE
);

CREATE TABLE answers (
    answer_id SERIAL PRIMARY KEY,
    session_id INT REFERENCES interview_sessions(session_id),
    question_id INT REFERENCES questions(question_id),
    answer_text TEXT,
    score INT,
    ai_feedback TEXT
);

CREATE TABLE audit_log (
    log_id SERIAL PRIMARY KEY,
    action VARCHAR(100),
    log_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (full_name, email, password, role) VALUES
('Mansab Ali', 'mansab@gmail.com', '12345', 'student'),
('Ali Ahmed', 'ali@gmail.com', '12345', 'student'),
('Admin', 'admin@gmail.com', 'admin123', 'admin');

INSERT INTO job_roles (role_name, description) VALUES
('Software Developer', 'Programming and development'),
('Data Analyst', 'Data and SQL analysis'),
('Web Developer', 'Frontend and backend development');

INSERT INTO questions (role_id, question_text, difficulty, category) VALUES
(1, 'What is OOP?', 'Easy', 'Programming'),
(1, 'Explain polymorphism.', 'Medium', 'Programming'),
(2, 'What is a JOIN in SQL?', 'Easy', 'Database'),
(2, 'Difference between WHERE and HAVING?', 'Medium', 'Database'),
(3, 'What is HTML?', 'Easy', 'Web');

INSERT INTO interview_sessions (user_id, role_id, total_score, status, session_date) VALUES
(1, 1, 85, 'Completed', '2026-12-20'),
(2, 2, 78, 'Completed', '2026-12-21');

INSERT INTO answers (session_id, question_id, answer_text, score, ai_feedback) VALUES
(1, 1, 'OOP is object oriented programming.', 90, 'Good answer'),
(1, 2, 'Polymorphism means many forms.', 80, 'Good, add example'),
(2, 3, 'JOIN combines tables.', 85, 'Correct answer');

-- Join Query
SELECT u.full_name, j.role_name, s.total_score, s.status
FROM interview_sessions s
JOIN users u ON s.user_id = u.user_id
JOIN job_roles j ON s.role_id = j.role_id;

-- Function 1
CREATE OR REPLACE FUNCTION get_average_score(p_session_id INT)
RETURNS NUMERIC AS $$
DECLARE avg_score NUMERIC;
BEGIN
    SELECT AVG(score) INTO avg_score FROM answers
    WHERE session_id = p_session_id;
    RETURN avg_score;
END;
$$ LANGUAGE plpgsql;

SELECT get_average_score(1);

-- Function 2
CREATE OR REPLACE FUNCTION count_questions(p_role_id INT)
RETURNS INT AS $$
DECLARE total INT;
BEGIN
    SELECT COUNT(*) INTO total FROM questions
    WHERE role_id = p_role_id;
    RETURN total;
END;
$$ LANGUAGE plpgsql;

SELECT count_questions(1);

-- Procedure 1
CREATE OR REPLACE PROCEDURE add_question(
    p_role_id INT, p_text TEXT, p_difficulty VARCHAR, p_category VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO questions (role_id, question_text, difficulty, category)
    VALUES (p_role_id, p_text, p_difficulty, p_category);
END;
$$;

CALL add_question(1, 'What is a class?', 'Easy', 'Programming');

-- Procedure 2
CREATE OR REPLACE PROCEDURE update_session_score(
    p_session_id INT, p_score INT)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE interview_sessions
    SET total_score = p_score, status = 'Completed'
    WHERE session_id = p_session_id;
END;
$$;

CALL update_session_score(1, 88);

-- Trigger 1: Audit Log
CREATE OR REPLACE FUNCTION log_answer()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO audit_log (action)
    VALUES ('New answer inserted, ID: ' || NEW.answer_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_answer_insert
AFTER INSERT ON answers
FOR EACH ROW EXECUTE FUNCTION log_answer();

-- Trigger 2: Check Score
CREATE OR REPLACE FUNCTION check_score()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.score < 0 OR NEW.score > 100 THEN
        RAISE EXCEPTION 'Score must be between 0 and 100';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_score
BEFORE INSERT ON answers
FOR EACH ROW EXECUTE FUNCTION check_score();

SELECT * FROM audit_log;
