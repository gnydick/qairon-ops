package com.qairon.jenkins.repos


import java.util.regex.Matcher;
import java.util.regex.Pattern;

class Repo {
    /*
     * The pattern here should reflect the regex for checking for immutable code release
     * e.g.
     * git: "tags/.*"
     * p4: "label/.*"
     *
     */
    private final Pattern immutableTagPattern = Pattern.compile("immutable/.*");

    private String name;
    private String url;
    private String cred_secret_arn;


    public Repo(String name, String url, String cred_secret_arn) {
        this.name = name;
        this.url = url;
        this.cred_secret_arn = cred_secret_arn;
    }

    /*
     * Every method in these classes return nothing. They either upload something, or they grab something and
     * put it in the file system
     *
     * The "url" for every method provides all of the information needed to access the main
     */

    public  void getArtifact(String sourceName, String destName) throws Exception{}

    public  void putArtifact(String sourceName, String destName) throws Exception{}

    public void get_immutable_code(String immutableTag) throws Exception {
        if (this.checkImmutable(immutableTag)) {
            this.getCode(immutableTag);
        } else {
            throw new Exception("not immutable tag/label");
        }

    }

    public void getCode(String branch) throws Exception {
    }

    public void pushCode(String url) throws Exception {
    }

    public void tagImmutableCode(String immutableTag) throws Exception {
        if (!checkImmutable(immutableTag)) {
            throw new Exception("not immutable tag/label");
        } else {
            System.out.println("push code here");
        }
    }

    private boolean checkImmutable(String immutableTag) {
        Matcher immutableTagMatcher = this.immutableTagPattern.matcher(immutableTag);
        return immutableTagMatcher.find();
    }

    String getRepoName() {
        return this.name;
    }

}
