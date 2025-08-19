defmodule WebRtcBasics.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      WebRtcBasicsWeb.Telemetry,
      WebRtcBasics.Repo,
      {DNSCluster, query: Application.get_env(:web_rtc_basics, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: WebRtcBasics.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: WebRtcBasics.Finch},
      # Start a worker by calling: WebRtcBasics.Worker.start_link(arg)
      # {WebRtcBasics.Worker, arg},
      # Start to serve requests, typically the last entry
      WebRtcBasicsWeb.Endpoint,
      WebRtcBasics.RoomsStore
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: WebRtcBasics.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    WebRtcBasicsWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
