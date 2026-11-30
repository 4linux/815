set -eu
export DEBIAN_FRONTEND=noninteractive

sh -c 'echo "deb https://apt-archive.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'

wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | apt-key add -

apt-get update
echo "[OK] APT source list updated"

apt-get install -y postgresql-14 ruby unzip
echo "[OK] PostgreSQL installed"

rm -f /etc/postgresql/14/main/pg_hba.conf

echo 'local    all             all               trust' > /etc/postgresql/14/main/pg_hba.conf
echo 'host    all             all          127.0.0.1/32             trust' >> /etc/postgresql/14/main/pg_hba.conf

echo 'Restarting PostgreSQL ... ' && systemctl restart postgresql

wget --quiet https://jdbc.postgresql.org/download/postgresql-42.3.1.jar -P /home/sysadmin/ && echo "[OK] JDBC driver downloaded"

if [ ! -d /home/sysadmin/movielens.sql/.git ]; then
  git clone https://github.com/ankane/movielens.sql.git /home/sysadmin/movielens.sql
fi
echo "[OK] Movielens downloaded"

cd /home/sysadmin/movielens.sql/

wget --quiet https://files.grouplens.org/datasets/movielens/ml-100k.zip

unzip -o ml-100k.zip > /dev/null
echo "[OK] dump Movielens descompressed"

ruby generate.rb ml-100k > movielens.sql


