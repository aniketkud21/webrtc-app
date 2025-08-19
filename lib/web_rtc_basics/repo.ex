defmodule WebRtcBasics.Repo do
  use Ecto.Repo,
    otp_app: :web_rtc_basics,
    adapter: Ecto.Adapters.Postgres
end
