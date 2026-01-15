package com.jzy.class2.entity;


public class Gonggao {
    private Integer id;
    private String title;
    private String content;
    private String datetime;


    public Gonggao() {}


    public Gonggao(Integer id, String title, String content, String datetime) {
        this.id = id;
        this.title = title;
        this.content = content;
        this.datetime = datetime;
    }


    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getDatetime() { return datetime; }
    public void setDatetime(String datetime) { this.datetime = datetime; }

    @Override
    public String toString() {
        return "Gonggao{" +
                "id=" + id +
                ", title='" + title + '\'' +
                ", content='" + content + '\'' +
                ", datetime='" + datetime + '\'' +
                '}';
    }
}