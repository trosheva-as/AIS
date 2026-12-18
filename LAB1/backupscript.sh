#!/bin/bash
# скрипт резервного копирования
# ЛР №1
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"	#путь к папке где лежит текущий скрипт
ARCHIVE_DIR="${SCRIPT_DIR}/backup"		#бэкапы будем складывать сюда
DATE_TIME=$(date +%Y-%m-%d_%H-%M-%S)		#метка времени
ARCHIVE_NAME="${DATE_TIME}.tgz"
DST="${ARCHIVE_DIR}/${ARCHIVE_NAME}"
# проверка на количество аргументов
if [ $# -ne 1 ]; then
	echo "Скрипт принимает только 1 аргумент - путь к каталогу!"
	exit 1
fi
# проверка абсолютного пути каталога
if [[ "$1" != /* ]]; then
	echo "Ошибка! Путь к каталогу должен быть абсолютным!"
	exit 1
fi
# проверка на каталог
if [ ! -d "$1" ]; then
	echo "Ошибка! '$1' не является каталогом или не существует."
	exit 1
fi

mkdir -p "$ARCHIVE_DIR"		# создание папки для бэкапа
tar -czf "$DST" -C "$(dirname "$1")" "$(basename "$1")"

if [ $? -eq 0 ]; then
	echo "Архив создан."
else
	echo "Ошибка! Архив не создан."
	exit 1
fi

# отправка на сервер
FTP_USER="student"
FTP_PASSWD="student"

echo "Процесс отправки архива на FTP-сервер..."
curl -s -T "$DST" "ftp://localhost/${ARCHIVE_NAME}" --user "${FTP_USER}:${FTP_PASSWD}"
# проверка
if [ $? -eq 0 ]; then
        echo "Архив отправлен на FTP-сервер."
else
    	echo "Ошибка! Архив не отправлен на FTP-сервер."
        exit 1
fi

