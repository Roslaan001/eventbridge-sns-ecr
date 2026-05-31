FROM ubuntu:18.04

# Install a package that likely has vulnerabilities in an old Ubuntu version
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]




