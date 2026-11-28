# Use the official PHP 8.2 image with Apache pre-installed
FROM php:8.2-apache

# Install the mysqli extension required by config.php to connect to MySQL/RDS
RUN docker-php-ext-install mysqli && docker-php-ext-enable mysqli

# Enable Apache mod_rewrite (useful for clean API routing in api.php)
RUN a2enmod rewrite

# Set the working directory inside the container
WORKDIR /var/www/html

# Copy the application files into the Apache web root
COPY . /var/www/html/

# Set proper ownership and permissions for the Apache user
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Expose port 80 for HTTP traffic
EXPOSE 80

# Start Apache in the foreground
CMD ["apache2-foreground"]
