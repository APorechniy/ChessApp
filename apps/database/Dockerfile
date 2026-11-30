FROM flyway/flyway:13.13.0

COPY apps/database/migrations /flyway/sql
# COPY apps/database/seeds /flyway/seeds
COPY apps/database/flyway.conf /flyway/conf/flyway.conf

CMD ["-locations=filesystem:/flyway/sql", "-locations=filesystem:/flyway/seeds", "migrate"]