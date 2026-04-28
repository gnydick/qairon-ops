package com.qairon.jenkins.repos

def push(repo, asset, upload_path) {
// utility class is made from @Library('utility_lib') _ that is rooted at the start of each bbd step;
    def upload_url = repo.url + "/" + upload_path
    println("Uploading ${asset} to ${upload_url}")
    def resp = sh(script: "aws s3 sync ${asset} ${upload_url} --no-progress", returnStdout:true).trim()
    println("Upload response: ${resp}")
    return [asset_path: "${upload_url}"]
}


def pull(repo, download_path, asset_path){
//  TODO: WIP; just simpliest example of how it works;
//  TODO: how to resolve P4 input args for pull as "repo, branch_id"????????
// utility class is made from @Library('utility_lib') _ that is rooted at the start of each bbd step;
// asset_name has no build_num in it, just ${service_id}.tar.gz in most cases expected;

    println("Downloading ${download_path} to ${asset_path}")
    def download_url = repo.url + "/" + download_path
    def resp = sh(script: "aws s3 sync ${download_url} ${asset_path} --no-progress", returnStdout:true).trim()
    println("Download response: ${resp}")
    return [asset_path: "${asset_path}"]
}


return this
