defmodule WebRtcBasicsWeb.ErrorJSONTest do
  use WebRtcBasicsWeb.ConnCase, async: true

  test "renders 404" do
    assert WebRtcBasicsWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert WebRtcBasicsWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
