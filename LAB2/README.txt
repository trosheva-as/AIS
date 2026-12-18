Лабораторная работа №2
Содержание:
	Используется 3 ВМ:
	ALT-Server - сервер 10.0.2.3
	ALT-11 - доверенный клиент 10.0.2.15
	ALT-Client - недоверенный клиент 10.0.2.4

	На ALT-Server был запущен ssh-сервер и настроены следующие правила доступа:
	sudo iptables -A INPUT -p tcp -s 10.0.2.15 --dport 22 -j ACCEPT - для доступа на сервер доверенному клиенту
	sudo iptables -A INPUT -p tcp --dport 22 -m state NEW -m recent  --set --name SSH_LIMIT - активация счетчика попыток входа на сервер
	sudo iptables -A INPUT -p tcp --dport 22 -m state NEW -m recent  --update --second 60 --hitcount 4 --name SSH_LIMIT -j DROP - при попытке входа в течение 60 сек 4 и более раз - доступ блокируется
	sudo iptables -A INPUT -p tcp --dport 22 -j DROP - блокируем все остальные адреса, кроме доверенного
	Далее подключаемся к серверу при помощи команды ssh student@10.0.2.3 сначала с ALT-11 (доверенного клиента), затем с ALT-Client (недоверенного клиента), в конце имитируем множественные попытки входа с ALT-Client в течение 60 секунд и проверяем работу правила 3.
	Сохраняем правила, чтобы не вводить их заново при помощи sudo iptables-save | sudo tee /etc/sysconfig/iptables
	На скриншоте Result.png представлены полученные результаты.
