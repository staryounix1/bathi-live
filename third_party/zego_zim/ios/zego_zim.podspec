#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint zego_zim.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'zego_zim'
  s.version          = '3.2.0'
  s.summary          = 'ZIM SDK for Flutter.'
  s.description      = <<-DESC
  ZIM Flutter SDK is a flutter plugin wrapper based on ZIM native Android / iOS SDK
                       DESC
  s.homepage         = 'https://zego.im'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ZEGO' => 'developer@zego.im' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.public_header_files = 'Classes/**/*.h'
  s.dependency 'Flutter'
  s.dependency 'ZIM','3.3.0'
  # 本地开发：ios/ZIM.xcframework 为指向本地调试版 SDK 的符号链接
  #s.vendored_frameworks = "ZIM.xcframework"
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386','ENABLE_BITCODE' => 'NO' }
end
