# Сборка образа
`docker build -t mtproto_proxy:latest .`

# Запуск контейнера
```
docker run -d \
  -p 8443:8443 \
  -e INT_PORT=8080 \
  -e EXT_PORT=443 \
  -e CLIENT_SECRET=your_secret_key \
  -e UPDATE_INTERVAL=86400 \
  --name mtproto_proxy \
  mtproto_proxy:latest
```

# Padding from client side
Due to some ISPs detecting MTProxy by packet sizes, random padding is added to packets if such mode is enabled.

It's only enabled for clients which request it.

Add dd prefix to secret (cafe...babe => ddcafe...babe) to enable this mode on client side.


# Original
https://github.com/TelegramMessenger/MTProxy
