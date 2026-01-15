package com.jzy.class2.entity;

// 系统用户实体类（对应admin_user表，add字段改为address）
public class SysUser {
    private String username;    // 用户名（主键）
    private String password;    // 密码
    private String realname;    // 真实姓名
    private Integer status;     // 状态：1-启用/0-禁用
    private String createTime;  // 创建时间
    private String lastLogin;   // 最后登录时间
    private String avater;      // 头像地址
    private String address;     // 替换add → address：用户地址

    // 无参构造
    public SysUser() {}

    // 全参构造（包含address字段）
    public SysUser(String username, String password, String realname, Integer status,
                   String createTime, String lastLogin, String avater, String address) {
        this.username = username;
        this.password = password;
        this.realname = realname;
        this.status = status;
        this.createTime = createTime;
        this.lastLogin = lastLogin;
        this.avater = avater;
        this.address = address; // 替换add → address
    }

    // Getter & Setter（add → address）
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getRealname() { return realname; }
    public void setRealname(String realname) { this.realname = realname; }
    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }
    public String getCreateTime() { return createTime; }
    public void setCreateTime(String createTime) { this.createTime = createTime; }
    public String getLastLogin() { return lastLogin; }
    public void setLastLogin(String lastLogin) { this.lastLogin = lastLogin; }
    public String getAvater() { return avater; }
    public void setAvater(String avater) { this.avater = avater; }
    public String getAddress() { return address; } // 替换add → address
    public void setAddress(String address) { this.address = address; } // 替换add → address

    @Override
    public String toString() {
        return "SysUser{" +
                "username='" + username + '\'' +
                ", password='***'" +
                ", realname='" + realname + '\'' +
                ", status=" + status +
                ", createTime='" + createTime + '\'' +
                ", lastLogin='" + lastLogin + '\'' +
                ", avater='" + avater + '\'' +
                ", address='" + address + '\'' + // 替换add → address
                '}';
    }
}