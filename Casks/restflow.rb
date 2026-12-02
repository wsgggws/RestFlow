cask "restflow" do
  version "0.23.0"
  sha256 "f20af7ca15d1c680820ca6eb69aab4f46592e8ea9ee4fcf34cd693d0ffd7255f"

  url "https://github.com/wsgggws/RestFlow/releases/download/v#{version}/RestFlow-#{version}-universal.app.zip"
  name "RestFlow"
  name "坐忘录"
  desc "Menu bar break timer with synchronized breaks across displays"
  homepage "https://github.com/wsgggws/RestFlow"

  depends_on macos: :ventura

  app "RestFlow.app"
end
