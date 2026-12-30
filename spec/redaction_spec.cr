require "./spec_helper"
require "http/server"
require "log/spec"
require "../src/constants"
require "../src/placeos-frontend-loader/client"

module PlaceOS::FrontendLoader
  describe "password redaction" do
    it "filters passwords from request logs, retaining other params" do
      handler = ActionController::LogHandler.new(LOG_FILTER_PARAMS, ms: true)
      handler.next = ->(_context : HTTP::Server::Context) { }

      params = URI::Params.encode({branch: "main", username: "steve", password: "s3cr=t&/+ value"})
      request = HTTP::Request.new("GET", "/api/frontend-loader/v1/remotes/repo/commits?#{params}")
      context = HTTP::Server::Context.new(request, HTTP::Server::Response.new(IO::Memory.new))

      Log.capture("action-controller") do |logs|
        handler.call(context)
        logs.check(:info, "")
        path = logs.entry.data[:path].as_s
        path.should eq "/api/frontend-loader/v1/remotes/repo/commits?branch=main&username=steve&password=[FILTERED]"
      end
    end

    it "filters passwords from client error messages" do
      server = HTTP::Server.new do |context|
        context.response.status_code = 500
        context.response.print "git failure"
      end
      address = server.bind_unused_port
      spawn { server.listen }

      begin
        error = expect_raises(ClientError) do
          Client.client(URI.parse("http://#{address}")) do |client|
            client.remote_commits("https://example.com/repo", branch: "main", username: "steve", password: "s3cr=t&/+ value")
          end
        end

        message = error.message.to_s
        message.should contain "branch=main&username=steve&password=[FILTERED] failed with git failure"
        message.should_not contain "s3cr"
        error.status_code.should eq 500
      ensure
        server.close
      end
    end

    it "retains params following the password in client error messages" do
      response = HTTP::Client::Response.new(404, "missing")
      error = ClientError.from_response("/folders?password=secret&branch=main", response)
      error.message.should eq "request to /folders?password=[FILTERED]&branch=main failed with missing"
    end
  end
end
