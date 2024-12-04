FROM xqdocker/ubuntu-ruby-1.8

RUN apt update
RUN apt install -y -f mysql-client=5.5*
RUN apt install -y nano
ARG RAILS_ENV=production


RUN mkdir -p /home/simon/lsd

# Copy application code
COPY . /home/simon/lsd

WORKDIR /home/simon/lsd
RUN gem install rake -v '0.8.3' \
    && gem install json -v '1.1.3' \
    && gem install rack -v '0.4.0' \
    && gem install mysql -v '2.8.1' \
    && gem install sendgrid-ruby -v '3.0.0'
RUN if [ "$RAILS_ENV" = "development" ]; then \
      echo "Installing ruby-debug for development environment"; \
      gem install ruby-debug -v '0.10.4'; \
    else \
      echo "Not installing ruby-debug because RAILS_ENV is not development"; \
    fi

# Make sure sql server is running...
# RUN rake db:drop db:create
# RUN mysql < db/lsd_development-Feb20-2011.sql

# Start the server by default, this can be overwritten at runtime
EXPOSE 3000
CMD ["./script/server"]
