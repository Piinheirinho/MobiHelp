# MobiHelp — Instalação e execução

## Windows

1. Instalar o [Git](https://git-scm.com/download/win) e o [Flutter SDK](https://docs.flutter.dev/install).
2. Adicionar a pasta `flutter/bin` ao PATH do Windows.
3. Instalar o Google Chrome.
4. Abrir a pasta do projeto no VS Code e executar no terminal:

```powershell
flutter doctor
flutter pub get
flutter run -d chrome
```

## macOS

1. Instalar o Git e o [Flutter SDK](https://docs.flutter.dev/install).
2. Adicionar o Flutter ao PATH. Por exemplo, se estiver instalado em `~/flutter`:

```bash
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

3. Instalar o Google Chrome.
4. Abrir o terminal na pasta do projeto e executar:

```bash
flutter doctor
flutter pub get
flutter run -d chrome
```

## GitHub Codespaces

1. No repositório GitHub, selecionar **Code > Codespaces > Create codespace**.
2. No terminal, instalar o Flutter (se ainda não estiver instalado):

```bash
git clone https://github.com/flutter/flutter.git -b stable "$HOME/flutter"
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
export PATH="$HOME/flutter/bin:$PATH"
```

3. Na pasta do projeto, executar:

```bash
flutter pub get
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080
```

4. Abrir o separador **Ports** e selecionar **Open in Browser** na porta `8080`.

## Parar a aplicação

Pressionar `Ctrl + C` no terminal.

> Executar os comandos na pasta que contém o ficheiro `pubspec.yaml`. A ligação ao Supabase deve estar previamente configurada. É necessária uma ligação à Internet.
