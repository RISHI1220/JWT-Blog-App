require 'openssl'
require 'base64'
require 'json'

class JsonWebToken
  ALGORITHM = 'RS256'
  
  class << self
    # Encode a payload into a JWT token
    def encode(payload, exp = 24.hours.from_now)
      payload[:exp] = exp.to_i
      
      header = {
        alg: ALGORITHM,
        typ: 'JWT'
      }
      
      segments = []
      segments << encode_segment(header)
      segments << encode_segment(payload)
      
      signing_input = segments.join('.')
      signature = sign(signing_input)
      segments << encode_segment(signature, false)
      
      segments.join('.')
    end
    
    # Decode a JWT token
    def decode(token)
      segments = token.split('.')
      
      raise JWT::DecodeError, 'Not enough segments' unless segments.length == 3
      
      header = decode_segment(segments[0])
      payload = decode_segment(segments[1])
      signature = decode_segment(segments[2], false)
      
      signing_input = segments[0..1].join('.')
      
      unless verify_signature(signing_input, signature)
        raise JWT::VerificationError, 'Signature verification failed'
      end
      
      if payload[:exp] && Time.at(payload[:exp]) < Time.now
        raise JWT::ExpiredSignature, 'Token has expired'
      end
      
      HashWithIndifferentAccess.new(payload)
    end
    
    private
    
    def encode_segment(data, json_encode = true)
      encoded_data = json_encode ? data.to_json : data
      base64_url_encode(encoded_data)
    end
    
    def decode_segment(segment, json_decode = true)
      decoded = base64_url_decode(segment)
      json_decode ? JSON.parse(decoded, symbolize_names: true) : decoded
    end
    
    def base64_url_encode(data)
      Base64.urlsafe_encode64(data, padding: false)
    end
    
    def base64_url_decode(data)
      # Add padding if needed
      padding_length = (4 - data.length % 4) % 4
      data += '=' * padding_length
      Base64.urlsafe_decode64(data)
    end
    
    def sign(data)
      private_key.sign(OpenSSL::Digest::SHA256.new, data)
    end
    
    def verify_signature(data, signature)
      public_key.verify(OpenSSL::Digest::SHA256.new, signature, data)
    end
    
    def private_key
      @private_key ||= OpenSSL::PKey::RSA.new(File.read(private_key_path))
    end
    
    def public_key
      @public_key ||= OpenSSL::PKey::RSA.new(File.read(public_key_path))
    end
    
    def private_key_path
      Rails.root.join('config', 'keys', 'private_key.pem')
    end
    
    def public_key_path
      Rails.root.join('config', 'keys', 'public_key.pem')
    end
  end
end

# Custom JWT exceptions
module JWT
  class DecodeError < StandardError; end
  class VerificationError < DecodeError; end
  class ExpiredSignature < DecodeError; end
end