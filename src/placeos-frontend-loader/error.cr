module PlaceOS::FrontendLoader
  class Error < Exception
    getter message

    def initialize(@message : String = "")
      super(@message)
    end
  end

  class ClientError < Error
    getter status_code

    def initialize(@status_code : Int32, message = "")
      super(message)
    end

    def initialize(path : String, @status_code : Int32, message : String)
      super("request to #{path} failed with #{message}")
    end

    def initialize(path : String, @status_code : Int32)
      super("request to #{path} failed")
    end

    # NOTE:: the message is likely to be logged by the service using the client,
    # so credentials in the query must not be included
    def self.from_response(path : String, response : HTTP::Client::Response)
      new(redact(path), response.status_code, response.body)
    end

    private def self.redact(path : String) : String
      path.gsub(/([?&]password=)[^&]*/, "\\1[FILTERED]")
    end
  end
end
