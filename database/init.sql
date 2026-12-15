CREATE ROLE application_user WITH LOGIN PASSWORD 'your_password';
CREATE ROLE pet_user WITH LOGIN PASSWORD 'your_password';
CREATE ROLE review_user WITH LOGIN PASSWORD 'your_password';
CREATE ROLE notification_user WITH LOGIN PASSWORD 'your_password';

CREATE DATABASE applications_db OWNER application_user;
CREATE DATABASE pets_db OWNER pet_user;
CREATE DATABASE reviews_db OWNER review_user;
CREATE DATABASE notifications_db OWNER notification_user;

REVOKE ALL ON DATABASE applications_db FROM PUBLIC;
REVOKE ALL ON DATABASE pets_db FROM PUBLIC;
REVOKE ALL ON DATABASE reviews_db FROM PUBLIC;
REVOKE ALL ON DATABASE notifications_db FROM PUBLIC;

GRANT ALL PRIVILEGES ON DATABASE applications_db TO application_user;
GRANT ALL PRIVILEGES ON DATABASE pets_db TO pet_user;
GRANT ALL PRIVILEGES ON DATABASE reviews_db TO review_user;
GRANT ALL PRIVILEGES ON DATABASE notifications_db TO notification_user;
