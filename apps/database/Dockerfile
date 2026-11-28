FROM flyway/flyway:13.13.0

COPY migrations /flyway/sql
COPY seeds /flyway/seeds
COPY flyway.conf /flyway/conf/flyway.conf

CMD ["-locations=filesystem:/flyway/sql", "-locations=filesystem:/flyway/seeds", "migrate"]