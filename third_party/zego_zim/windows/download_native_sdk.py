from __future__ import print_function
import os, sys, ssl, zipfile, shutil

THIS_SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))

# 记录当前 deps/release 对应的 VERSION URL；与 VERSION 不一致时视为脏缓存，重新下载
DOWNLOADED_MARK = 'deps/.downloaded_version'

def main():
    # 忽略 SSL 证书校验
    ssl._create_default_https_context = ssl._create_unverified_context

    deps_dir = os.path.join(THIS_SCRIPT_PATH, 'deps')

    # 读取 VERSION 文件，获取下载 URL
    with open(os.path.join(deps_dir, 'VERSION'), 'r') as f:
        url = f.read().strip()

    mark_path = os.path.join(THIS_SCRIPT_PATH, DOWNLOADED_MARK)
    downloaded_url = ''
    if os.path.exists(mark_path):
        with open(mark_path, 'r') as f:
            downloaded_url = f.read().strip()

    if os.path.exists(os.path.join(deps_dir, 'release')) and downloaded_url == url:
        print('[*] Native SDK already exists and matches VERSION, exit!')
        return 0

    if os.path.exists(os.path.join(deps_dir, 'release')):
        # release 目录存在但对应旧 VERSION（多为残留缓存），删除后重新下载
        print('[*] Native SDK exists but VERSION changed, re-download!')
        shutil.rmtree(os.path.join(deps_dir, 'release'), ignore_errors=True)

    artifact = os.path.join(deps_dir, url.split('/')[-1].split('?')[0])
    print('[*] Downloading native SDK from "{}"'.format(url))

    if sys.version_info.major == 2:
        import urllib
        urllib.urlretrieve(url, artifact)
    else:
        import urllib.request

        # 使用防盗链 Referer 下载
        req = urllib.request.Request(
            url,
            headers={'Referer': 'https://doc-zh.zego.im'}
        )
        with urllib.request.urlopen(req) as response, open(artifact, 'wb') as out:
            out.write(response.read())

    # 解压缩
    with zipfile.ZipFile(artifact, 'r') as f:
        f.extractall(deps_dir)
    print('[*] Download SDK success!')
    os.remove(artifact)

    with open(mark_path, 'w') as f:
        f.write(url)

if __name__ == '__main__':
    sys.exit(main())
