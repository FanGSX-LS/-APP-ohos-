package com.jzy.class2.util;

//处理返回状态码
public enum ResultCodeEnum {
    // 原有枚举（保持不变）
    SUCCESS(200,"success"),
    USERNAME_ERROR(501,"usernameError"),
    PARAM_ERROR(502,"paramError"),
    PASSWORD_ERROR(503,"passwordError"),
    NOTLOGIN(504,"notlogin"),
    USERNAME_USED(505,"usernameUsed"),
    ADDBOOK_ERROR(506,"addBookError"),
    UPDATEBOOK_ERROR(507,"updateBookError"),
    DELETEBOOK_ERROR(508,"deleteBookError"),
    ERROR(509,"operationError"),
    DB_ERROR(510,"dbOperationError"),
    REGISTER_ERROR(511,"registerError"),
    DATA_NOT_FOUND(512,"dataNotFound"), // 数据不存在
    UPDATE_ERROR(513,"updateError"),     // 编辑失败
    DELETE_ERROR(514,"deleteError"),
    ADD_ERROR(515,"addError"),
    DEPT_EXIST(516,"deptExist"), // 部门已存在
    DEPT_NAME_EXIST(517,"deptNameExist"),
    EMP_EXIST(518,"empExist"),
    TICKET_EXIST(519,"ticketExist"),
    SPOT_NOT_EXIST(520,"spotNotExist"),
    SPOT_EXIST(521,"spotExist"), // 新增：景区ID已存在
    DISH_EXIST(522,"dishExist" ),
    RESTAURANT_EXIST(523,"restaurantExist"), COMMENT_EXIST(524,"commentExist" ), RECOMMEND_EXIST(525,"recommendExist" );
    private Integer code;
    private String message;

    ResultCodeEnum(Integer code ,String message){
        this.code= code;
        this.message = message;
    }

    public Integer getCode() { return code; }
    public String getMessage() { return message; }
}