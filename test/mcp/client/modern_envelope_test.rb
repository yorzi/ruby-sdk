# frozen_string_literal: true

require "test_helper"
require "mcp/client/modern_envelope"

module MCP
  class Client
    class ModernEnvelopeTest < ActiveSupport::TestCase
      test "reserved fields replace caller metadata without duplicate JSON keys" do
        meta = {
          RequestEnvelope::PROTOCOL_VERSION_META_KEY => "old",
          RequestEnvelope::CLIENT_INFO_META_KEY => { name: "old" },
          RequestEnvelope::CLIENT_CAPABILITIES_META_KEY => { roots: {} },
          RequestEnvelope::CLIENT_INFO_META_KEY.to_sym => { name: "other" },
          "traceparent" => "trace",
        }.freeze

        request = ModernEnvelope.stamp(
          { "params" => { "_meta" => meta } },
          protocol_version: "2026-07-28",
          client_info: nil,
          capabilities: { elicitation: {} },
        )

        stamped = request.dig("params", "_meta")
        assert_equal 4, stamped.size
        assert_equal(
          {
            RequestEnvelope::PROTOCOL_VERSION_META_KEY => "2026-07-28",
            RequestEnvelope::CLIENT_INFO_META_KEY => nil,
            RequestEnvelope::CLIENT_CAPABILITIES_META_KEY => { "elicitation" => {} },
            "traceparent" => "trace",
          },
          JSON.parse(JSON.generate(stamped)),
        )
      end
    end
  end
end
