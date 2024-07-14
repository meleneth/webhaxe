FROM haxe:4.3.4 AS build

RUN mkdir -p /usr/src/app
WORKDIR /usr/src/app

# install dependencies
COPY *.hxml /usr/src/app/
RUN yes | haxelib install all

# compile the project
COPY . /usr/src/app
RUN haxe compile.hxml

FROM nginx

COPY --from=build /usr/src/app/hello.js /usr/share/nginx/html
COPY --from=build /usr/src/app/hello.js.map /usr/share/nginx/html
COPY --from=build /usr/src/app/index.html /usr/share/nginx/html
