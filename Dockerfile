# Chhanda Wellbeing Wish Center — Dockerfile for Render.com
# Render doesn't run PHP natively, so this packages your site with
# Apache + PHP inside a container that Render can build and run.

FROM php:8.2-apache

# Enable .htaccess support — needed so the "data" folder (which stores
# contact-form/newsletter submissions) stays blocked from public access.
RUN a2enmod rewrite \
    && sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

# Copy the entire website into Apache's web root
COPY . /var/www/html/

# Make sure the "data" folder is writable by the web server, so the
# contact form and newsletter signup can save their CSV records
RUN mkdir -p /var/www/html/data \
    && chown -R www-data:www-data /var/www/html/data \
    && chmod -R 775 /var/www/html/data

# Render assigns a port at runtime via the $PORT environment variable.
# Default to 8080 for local testing; Apache will pick up Render's actual
# value automatically at container startup.
ENV PORT=8080
RUN sed -i 's/80/${PORT}/g' /etc/apache2/sites-available/000-default.conf \
    && sed -i 's/80/${PORT}/g' /etc/apache2/ports.conf

EXPOSE 8080

CMD ["apache2-foreground"]
