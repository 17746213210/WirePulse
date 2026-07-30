Pod::Spec.new do |s|
  s.name             = 'WirePulse'
  s.version          = '1.0.0'
  s.summary          = 'Lightweight HTTP fetch and submit utilities in Swift.'
  s.description      = <<-DESC
WirePulse provides fetch and submit over URLSession using async/await.
  DESC
  s.homepage         = 'https://github.com/17746213210/WirePulse'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'KyleWhale' => 'kylej@bluewhaletech.pro' }
  s.source           = { :git => 'https://github.com/17746213210/WirePulse.git', :tag => s.version.to_s }

  s.ios.deployment_target = '12.0'
  s.swift_version = '5.0'

  s.source_files = 'WirePulse/**/*.swift'
end
