require File.dirname(__FILE__) + '/base'

module AfterShip
  module V4
    class Tracking < AfterShip::V4::Base
      # POST /trackings
      def self.create(tracking_number, params = {})
        if tracking_number.nil? || tracking_number.to_s.empty?
          raise ArgumentError, 'tracking_number is required.'
        else
          body = normalize_tracking_payload(params, tracking_number)
          new(:post, 'trackings', {}, body).call
        end
      end

      # POST /trackings/:slug/:tracking_number/retrack
      def self.retrack(slug, tracking_number, params = {})
        if slug.empty? || slug.nil? || tracking_number.empty? || tracking_number.nil?
          raise ArgumentError, 'slug and tracking_number are required.'
        end

        new(:post, "trackings/#{slug}/#{tracking_number}/retrack", params).call
      end

      # DELETE /trackings/:slug/:tracking_number
      def self.delete(slug, tracking_number, params = {})
        if slug.empty? || slug.nil? || tracking_number.empty? || tracking_number.nil?
          raise ArgumentError, 'slug and tracking_number are required.'
        end

        new(:delete, "trackings/#{slug}/#{tracking_number}", params).call
      end

      # DELETE /trackings/:id
      def self.delete_by_id(id)
        raise ArgumentError, 'id is required.' if id.empty? || id.nil?

        new(:delete, "trackings/#{id}").call
      end

      # GET /trackings/:slug/:tracking_number
      def self.get(slug, tracking_number, params = {})
        if slug.empty? || slug.nil? || tracking_number.empty? || tracking_number.nil?
          raise ArgumentError, 'slug and tracking_number are required.'
        end

        new(:get, "trackings/#{slug}/#{tracking_number}", params).call
      end

      # GET /trackings/:id
      def self.get_by_id(id, params = {})
        raise ArgumentError, 'id is required.' if id.empty? || id.nil?

        new(:get, "trackings/#{id}", params).call
      end

      # GET /trackings
      def self.get_all(params = {})
        new(:get, 'trackings', params).call
      end

      # GET /trackings/exports
      def self.export(params = {})
        new(:get, 'trackings/exports', params).call
      end

      # PUT /trackings/:slug/:tracking_number
      def self.update(slug, tracking_number, params = {})
        if slug.empty? || slug.nil? || tracking_number.empty? || tracking_number.nil?
          raise ArgumentError, 'slug and tracking_number are required.'
        end

        body = normalize_tracking_payload(params)
        new(:put, "trackings/#{slug}/#{tracking_number}", {}, body).call
      end

      # Deprecated
      # POST /trackings/:slug/:tracking_number/reactivate
      def self.reactivate(_slug, _tracking_number)
        raise StandardError, 'This method is deprecated, please use "retrack" instead'
      end

      def self.normalize_tracking_payload(params = {}, tracking_number = nil)
        body = (params || {}).dup
        body[:tracking_number] = tracking_number if tracking_number && body[:tracking_number].nil?

        body[:destination_country_region] = body.delete(:destination_country_iso3) if body.key?(:destination_country_iso3)
        body[:origin_country_region] = body.delete(:origin_country_iso3) if body.key?(:origin_country_iso3)
        body[:tracking_origin_country_region] = body.delete(:tracking_origin_country) if body.key?(:tracking_origin_country)
        body[:tracking_destination_country_region] = body.delete(:tracking_destination_country) if body.key?(:tracking_destination_country)

        if body[:emails].is_a?(String)
          body[:emails] = [body[:emails]]
        end

        if body[:smses].is_a?(String)
          body[:smses] = [body[:smses]]
        end

        if body.key?(:customer_name) || body.key?(:emails) || body.key?(:smses)
          customers = body[:customers] || []
          customer = customers.first.is_a?(Hash) ? customers.first.dup : {}

          customer[:name] = body.delete(:customer_name) if body.key?(:customer_name) && customer[:name].nil?
          customer[:email] = body.delete(:emails).first if body.key?(:emails) && body[:emails].is_a?(Array) && !body[:emails].empty? && customer[:email].nil?
          customer[:phone_number] = body.delete(:smses).first if body.key?(:smses) && body[:smses].is_a?(Array) && !body[:smses].empty? && customer[:phone_number].nil?

          body[:customers] = [customer] unless customer.empty?
        end

        body
      end
      private_class_method :normalize_tracking_payload
    end
  end
end
