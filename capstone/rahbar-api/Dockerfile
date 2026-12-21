FROM python:3.12-alpine
WORKDIR /app
COPY server.py /app/server.py
ENV PORT=8080 APP_VERSION=v1.0.0
EXPOSE 8080
USER 10001:10001
CMD ["python", "/app/server.py"]
