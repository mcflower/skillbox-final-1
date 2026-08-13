# Клонирование репозитория
Выполните клонирование кода размещенного в [репозитории](https://github.com/mcflower/skillbox-final-1/tree/master)
```
git clone git@github.com:mcflower/skillbox-final-1.git
```
# Сборка образа
Из корневой папки проекта соберите образ из Docker файла
```
docker build -t sfera_ws_project .
```
# Запуск Docker файла
После успешной сборки проекта запустите контейнер
```
docker run -it --rm --device=/dev/video0:/dev/video0 -e DISPLAY=$DISPLAY sfera_ws_project
```

# Подключение
Подключитесь к контейнеру. Для этого для начала узнайте id запущенного контейнера командой
```
docker ps
```
Найдите в результатах выдачи ваш проект sfera_ws_project

В терминале выполните команду по подключению
```
docker exec -it [полученный ид контейнера] /bin/bash
```

# Запуск
В терминале с которого был выполнен вход в контейнер запустите ядро roscore
```
roscore
```
В новом терминале выполните шаг "Подключение"

Запустите launch файл
```
roslaunch sfera_bringup hardware.launch rviz:=true
```
После успешного запуска камера вашего ноутбука активируется

### Поздравляю! Проект успешно запущен.
