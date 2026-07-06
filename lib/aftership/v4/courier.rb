require File.dirname(__FILE__) + '/base'

module AfterShip
  module V4
    class Courier < AfterShip::V4::Base
      # GET /couriers
      # Return a list of couriers activated at your AfterShip account.
      def self.get
        new(:get, 'couriers').call
      end

      # GET /couriers/all
      # Return a list of all couriers.
      def self.get_all
        new(:get, 'couriers/all').call
      end

      # POST /couriers/detect
      # Return a list of matched couriers based on tracking number format and selected couriers or a list of couriers.
      def self.detect(tracking = nil)
        if tracking.nil?
          raise ArgumentError, 'tracking object is required.'
        else
          body = tracking.is_a?(Hash) ? tracking.dup : { tracking_number: tracking }
          body[:destination_country_region] = body.delete(:destination_country_iso3) if body.key?(:destination_country_iso3)
          body[:origin_country_region] = body.delete(:origin_country_iso3) if body.key?(:origin_country_iso3)
          body[:tracking_origin_country_region] = body.delete(:tracking_origin_country) if body.key?(:tracking_origin_country)
          body[:tracking_destination_country_region] = body.delete(:tracking_destination_country) if body.key?(:tracking_destination_country)
          new(:post, 'couriers/detect', {}, body).call
        end
      end
    end
  end
end
