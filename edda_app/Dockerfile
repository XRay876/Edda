# # ===========================
# # Stage 1: Get and configure Flutter SDK
# # ===========================
# FROM debian:bullseye AS flutter-sdk

# RUN apt-get update && apt-get install -y \
#     curl \
#     git \
#     xz-utils \
#     unzip \
#   && rm -rf /var/lib/apt/lists/*

# # Download Flutter 3.16.9 (Dart >=3.2.3)
# WORKDIR /tmp
# RUN curl -LO https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.29.2-stable.tar.xz
# RUN tar xf flutter_linux_3.29.2-stable.tar.xz
# RUN mv flutter /opt/flutter && chown -R 1000:1000 /opt/flutter


# # Add Flutter to PATH
# ENV PATH="/opt/flutter/bin:${PATH}"

# # Mark /opt/flutter as safe
# RUN git config --global --add safe.directory /opt/flutter

# # Precache web artifacts
# RUN flutter precache --web

# # Check versions
# RUN flutter --version
# RUN dart --version

# # ===========================
# # Stage 2: Build your Flutter web app
# # ===========================
# FROM flutter-sdk AS build

# # Create a normal user
# RUN useradd -ms /bin/bash flutteruser
# USER flutteruser

# WORKDIR /app

# RUN flutter config --no-analytics

# # Copy pubspec first for caching
# COPY pubspec.* ./
# RUN flutter pub get

# # Copy the rest
# COPY . .

# # Build the web release
# RUN flutter build web --release

# # ===========================
# # Stage 3: Production image
# # ===========================
# FROM nginx:alpine
# COPY --from=build /app/build/web /usr/share/nginx/html
# EXPOSE 80
# CMD ["nginx", "-g", "daemon off;"]


###############################
# Stage 0 – base + Flutter SDK
###############################
FROM debian:bullseye AS flutter-sdk

ARG FLUTTER_VERSION=3.29.2-stable
ARG FLUTTER_URL=https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}.tar.xz

# system deps
RUN apt-get update && \
    apt-get install -y curl git xz-utils unzip && \
    rm -rf /var/lib/apt/lists/*

# unprivileged builder user (uid 1000 will match later)
RUN useradd -ms /bin/bash -u 1000 flutteruser

USER flutteruser
WORKDIR /home/flutteruser

# download & unpack SDK as the same user
RUN curl -LO ${FLUTTER_URL} && tar xf flutter_linux_${FLUTTER_VERSION}.tar.xz
ENV PATH="/home/flutteruser/flutter/bin:${PATH}"

# initial config + web artifacts
RUN flutter config --no-analytics && flutter precache --web

# move SDK to a system location; give ownership back to flutteruser
USER root
RUN mv /home/flutteruser/flutter /opt/flutter && \
    chown -R flutteruser:flutteruser /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"

###############################
# Stage 1 – build the app
###############################
FROM flutter-sdk AS build

# give flutteruser a writable workspace
RUN mkdir /app && chown -R flutteruser:flutteruser /app

# now switch to the un-privileged user
USER flutteruser
WORKDIR /app

# cache pub deps
COPY --chown=flutteruser:flutteruser pubspec.* ./
RUN flutter pub get

# copy sources & build
COPY --chown=flutteruser:flutteruser . .
RUN flutter build web --release

###############################
# Stage 2 – tiny runtime image
###############################
FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
