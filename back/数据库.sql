/*
 Navicat Premium Dump SQL

 Source Server         : localhost_3306
 Source Server Type    : MySQL
 Source Server Version : 50726 (5.7.26)
 Source Host           : localhost:3306
 Source Schema         : devstudio

 Target Server Type    : MySQL
 Target Server Version : 50726 (5.7.26)
 File Encoding         : 65001

 Date: 12/01/2026 23:19:54
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for admin_user
-- ----------------------------
DROP TABLE IF EXISTS `admin_user`;
CREATE TABLE `admin_user`  (
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户名（唯一标识）',
  `password` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '密码',
  `realname` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '真实姓名',
  `status` tinyint(1) NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `last_login` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最后登录时间（NULL表示从未登录）',
  `avater` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '头像地址（URL）',
  `address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '地址',
  PRIMARY KEY (`username`) USING BTREE COMMENT '用户名作为主键，确保唯一性'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '系统管理员账户信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of admin_user
-- ----------------------------
INSERT INTO `admin_user` VALUES ('13644556677', '123456', '孙十二', 1, '2026-01-01 08:45:00', '2026-01-12 16:21:03', 'https://free.picui.cn/free/2026/01/12/6964a23cdf09b.jpeg', '绿城小区8栋2单元308室');
INSERT INTO `admin_user` VALUES ('13812345670', '123456', '李四', 1, '2026-01-01 08:05:00', '2026-01-09 14:20:10', 'https://free.picui.cn/free/2026/01/12/6964a252edb97.jpeg', '幸福小区2栋1单元501室');
INSERT INTO `admin_user` VALUES ('13909876541', '123456', '张三', 1, '2026-01-01 08:00:00', '2026-01-10 09:15:20', 'https://free.picui.cn/free/2026/01/12/6964a253349c3.jpeg', '幸福小区1栋2单元302室');
INSERT INTO `admin_user` VALUES ('15822334455', '123456', '王五', 1, '2026-01-01 08:10:00', '2026-01-08 10:30:05', 'https://free.picui.cn/free/2026/01/12/6964a252ea680.jpeg', '阳光小区3栋4单元204室');
INSERT INTO `admin_user` VALUES ('15933445566', '123456', '郑十', 1, '2026-01-01 08:35:00', '2026-01-03 15:35:55', 'https://free.picui.cn/free/2026/01/12/6964a23c76ef6.jpeg', '星河小区7栋3单元801室');
INSERT INTO `admin_user` VALUES ('16699887766', '123456', '吴九', 1, '2026-01-01 08:30:00', '2026-01-04 11:50:40', 'https://free.picui.cn/free/2026/01/12/6964a23c5753e.jpeg', '星河小区2栋6单元705室');
INSERT INTO `admin_user` VALUES ('17811223344', '123456', '孙七', 1, '2026-01-01 08:20:00', '2026-01-06 08:10:20', 'https://free.picui.cn/free/2026/01/12/6964a252be388.jpeg', '丽景小区1栋3单元101室');
INSERT INTO `admin_user` VALUES ('18507870000', '123456', '超级管理员', 1, '2026-01-12 15:01:01', '2026-01-12 23:08:45', 'https://free.picui.cn/free/2026/01/11/69635d24c0570.jpg', '航天基地·总裁会议室');
INSERT INTO `admin_user` VALUES ('18866778899', '123456', '赵六', 1, '2026-01-01 08:15:00', '2026-01-07 16:45:30', 'https://free.picui.cn/free/2026/01/12/6964a252d6852.jpeg', '阳光小区5栋2单元603室');
INSERT INTO `admin_user` VALUES ('18977889900', '123456', '钱十一', 1, '2026-01-01 08:40:00', NULL, 'https://free.picui.cn/free/2026/01/12/6964a23cebd0b.jpeg', '绿城小区3栋1单元906室');
INSERT INTO `admin_user` VALUES ('19855667788', '123456', '周八', 1, '2026-01-01 08:25:00', '2026-01-05 19:25:15', 'https://free.picui.cn/free/2026/01/12/6964a23cbcc2a.jpeg', '丽景小区4栋5单元402室');

-- ----------------------------
-- Table structure for gonggao
-- ----------------------------
DROP TABLE IF EXISTS `gonggao`;
CREATE TABLE `gonggao`  (
  `id` int(255) NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标题',
  `content` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '内容',
  `datetime` datetime NOT NULL COMMENT '日期',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = MyISAM AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of gonggao
-- ----------------------------
INSERT INTO `gonggao` VALUES (1, '小区春节期间物业服务安排', '春节期间（2月10日-2月17日）物业值班时间调整为9:00-17:00，垃圾清运每日1次，停水停电将提前1天通知。', '2026-01-05 09:00:00');
INSERT INTO `gonggao` VALUES (2, '小区消防设施检查通知', '本周六（1月18日）将对全小区消防栓、灭火器进行全面检查，请各住户配合，勿占用消防通道。', '2026-01-06 10:30:00');
INSERT INTO `gonggao` VALUES (3, '小区绿化维护公告', '1月20日-1月22日将对小区绿化带进行修剪和补种，期间部分区域可能临时封闭，敬请谅解。', '2026-01-07 14:15:00');
INSERT INTO `gonggao` VALUES (4, '关于小区停车位规范管理的通知', '即日起，无车位车辆禁止占用他人车位，违规将联系拖车处理，望各位车主自觉遵守。', '2026-01-08 08:45:00');
INSERT INTO `gonggao` VALUES (5, '小区老年活动中心开放通知', '老年活动中心新增棋牌区和图书角，每日8:00-18:00开放，欢迎小区老年人前往体验。', '2026-01-09 11:20:00');
INSERT INTO `gonggao` VALUES (6, '小区电梯维保通知', '1月15日-1月17日，1栋、2栋电梯将分时段维保，每次维保1小时，具体时间贴于电梯口。', '2026-01-10 16:00:00');
INSERT INTO `gonggao` VALUES (7, '春节小区装饰布置征集意见', '现征集小区春节装饰方案，住户可到物业办公室提交建议，截止时间1月20日。', '2026-01-11 09:30:00');
INSERT INTO `gonggao` VALUES (8, '小区水费缴纳提醒', '1月份水费已出账，请各位住户于1月20日前完成缴纳，可通过物业小程序或线下缴纳。', '2026-01-04 15:40:00');
INSERT INTO `gonggao` VALUES (9, '小区宠物管理规定公示', '小区内遛狗必须牵绳，宠物粪便需及时清理，违规者将处以50-200元罚款。', '2026-01-03 10:10:00');
INSERT INTO `gonggao` VALUES (10, '小区便民服务日通知', '1月25日将举办便民服务日，提供免费理发、家电维修、血压测量等服务，地点在小区广场。', '2026-01-02 13:25:00');

-- ----------------------------
-- Table structure for news
-- ----------------------------
DROP TABLE IF EXISTS `news`;
CREATE TABLE `news`  (
  `news_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '新闻ID（主键）',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '发布用户（关联admin_user表）',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '新闻标题（不可空）',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '新闻内容（不可空）',
  `image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '新闻图片（可空）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  PRIMARY KEY (`news_id`) USING BTREE,
  INDEX `fk_news_user`(`username`) USING BTREE,
  CONSTRAINT `fk_news_user` FOREIGN KEY (`username`) REFERENCES `admin_user` (`username`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of news
-- ----------------------------
INSERT INTO `news` VALUES (1, '13909876541', '幸福小区开展垃圾分类宣传活动', '为提升小区住户垃圾分类意识，1月10日上午，幸福小区物业联合社区居委会在小区广场开展了垃圾分类宣传活动。活动现场设置了宣传展板、发放了宣传手册，志愿者还现场演示了垃圾分类方法，受到住户一致好评。', '', '2026-01-10 10:00:00');
INSERT INTO `news` VALUES (2, '13812345670', '阳光小区加装电梯项目正式动工', '备受关注的阳光小区3栋、5栋加装电梯项目于1月8日正式动工，该项目总投资120万元，预计3个月内完工，将解决高层住户上下楼不便的问题。', '', '2026-01-08 14:00:00');
INSERT INTO `news` VALUES (4, '18866778899', '星河小区完成充电桩改造升级', '星河小区近期完成了充电桩改造升级，新增20个快充充电桩，解决了小区电动车充电难、充电慢的问题，方便了住户出行。', '', '2026-01-07 09:30:00');
INSERT INTO `news` VALUES (5, '17811223344', '绿城小区获评“市级文明小区”称号', '近日，绿城小区凭借优美的环境、完善的管理、和谐的邻里关系，成功获评2025年度“市级文明小区”称号，是本片区唯一获此殊荣的小区。', '', '2026-01-11 11:00:00');
INSERT INTO `news` VALUES (6, '19855667788', '幸福小区儿童游乐区新增设施', '为丰富小区儿童的休闲生活，幸福小区物业近期为儿童游乐区新增了滑滑梯、摇摇马、秋千等设施，已完成安装并投入使用。', '', '2026-01-06 15:00:00');
INSERT INTO `news` VALUES (7, '16699887766', '阳光小区开展冬季供暖检查', '为保障冬季供暖质量，阳光小区物业从1月4日开始对小区供暖管道、暖气片进行全面检查，发现问题及时维修，确保住户温暖过冬。', '', '2026-01-04 10:00:00');
INSERT INTO `news` VALUES (8, '15933445566', '丽景小区清理楼道堆积物', '1月9日，丽景小区物业联合社区工作人员对各楼栋楼道堆积物进行了集中清理，消除了消防安全隐患，保持了楼道整洁。', '', '2026-01-09 14:30:00');
INSERT INTO `news` VALUES (9, '18977889900', '星河小区组织义务植树活动', '1月12日，星河小区组织住户开展义务植树活动，共种植樱花树、桂花树50余棵，进一步美化了小区环境。', '', '2026-01-12 09:00:00');
INSERT INTO `news` VALUES (10, '13644556677', '绿城小区成立业主志愿服务队', '为更好地服务小区住户，绿城小区近日成立了业主志愿服务队，首批队员30人，将开展邻里帮扶、环境维护等志愿服务。', '', '2026-01-05 16:00:00');

-- ----------------------------
-- Table structure for news_comment
-- ----------------------------
DROP TABLE IF EXISTS `news_comment`;
CREATE TABLE `news_comment`  (
  `comment_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '评论ID（主键）',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '评论用户名（关联admin_user表的username）',
  `news_id` int(11) NOT NULL COMMENT '关联新闻ID（关联news表）',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '评论内容',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
  PRIMARY KEY (`comment_id`) USING BTREE,
  INDEX `fk_comment_user`(`username`) USING BTREE,
  INDEX `fk_comment_news`(`news_id`) USING BTREE,
  CONSTRAINT `fk_comment_news` FOREIGN KEY (`news_id`) REFERENCES `news` (`news_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_comment_user` FOREIGN KEY (`username`) REFERENCES `admin_user` (`username`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 64 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of news_comment
-- ----------------------------
INSERT INTO `news_comment` VALUES (1, '13812345670', 1, '垃圾分类很有必要，希望物业多开展这类活动！', '2026-01-10 10:15:00');
INSERT INTO `news_comment` VALUES (2, '15822334455', 1, '现场的志愿者都很耐心，我家老人学会了怎么分类垃圾，谢谢！', '2026-01-10 10:20:00');
INSERT INTO `news_comment` VALUES (3, '18866778899', 1, '建议以后每月都搞一次这类宣传，巩固大家的意识。', '2026-01-10 10:25:00');
INSERT INTO `news_comment` VALUES (4, '17811223344', 1, '活动办得不错，就是现场人有点多，下次可以分时段开展。', '2026-01-10 10:30:00');
INSERT INTO `news_comment` VALUES (5, '19855667788', 1, '支持垃圾分类，共建美好小区！', '2026-01-10 10:35:00');
INSERT INTO `news_comment` VALUES (6, '13909876541', 2, '终于动工了！我家住在7楼，盼加装电梯盼了好久。', '2026-01-08 14:10:00');
INSERT INTO `news_comment` VALUES (7, '16699887766', 2, '希望施工期间尽量减少噪音，不影响住户休息。', '2026-01-08 14:15:00');
INSERT INTO `news_comment` VALUES (8, '15933445566', 2, '请问电梯费用怎么分摊？有具体方案吗？', '2026-01-08 14:20:00');
INSERT INTO `news_comment` VALUES (9, '18977889900', 2, '点赞！这是实实在在为高层住户办实事。', '2026-01-08 14:25:00');
INSERT INTO `news_comment` VALUES (10, '13644556677', 2, '施工进度能定期公示吗？想知道大概什么时候能用。', '2026-01-08 14:30:00');
INSERT INTO `news_comment` VALUES (16, '13909876541', 4, '太好了！再也不用排队充电了，快充速度也快。', '2026-01-07 09:40:00');
INSERT INTO `news_comment` VALUES (17, '15822334455', 4, '充电桩的位置规划得很合理，不占用行车道。', '2026-01-07 09:45:00');
INSERT INTO `news_comment` VALUES (18, '17811223344', 4, '充电费用是多少？和外面的充电桩比贵不贵？', '2026-01-07 09:50:00');
INSERT INTO `news_comment` VALUES (19, '19855667788', 4, '建议安装防雨棚，下雨天充电更方便。', '2026-01-07 09:55:00');
INSERT INTO `news_comment` VALUES (20, '18977889900', 4, '物业办事效率高，点个赞！', '2026-01-07 10:00:00');
INSERT INTO `news_comment` VALUES (21, '13812345670', 5, '恭喜绿城小区！实至名归，小区环境确实好。', '2026-01-11 11:10:00');
INSERT INTO `news_comment` VALUES (22, '18866778899', 5, '作为绿城小区住户，感到很自豪！', '2026-01-11 11:15:00');
INSERT INTO `news_comment` VALUES (23, '19855667788', 5, '希望其他小区也能向绿城学习，共同进步。', '2026-01-11 11:20:00');
INSERT INTO `news_comment` VALUES (24, '15933445566', 5, '获奖后物业会不会有更多改进措施？', '2026-01-11 11:25:00');
INSERT INTO `news_comment` VALUES (25, '13644556677', 5, '恭喜！这是全体住户和物业共同努力的结果。', '2026-01-11 11:30:00');
INSERT INTO `news_comment` VALUES (26, '13909876541', 6, '太好了！我家孩子终于有新的游乐设施玩了。', '2026-01-06 15:10:00');
INSERT INTO `news_comment` VALUES (27, '15822334455', 6, '建议定期检查设施安全，确保孩子玩耍安全。', '2026-01-06 15:15:00');
INSERT INTO `news_comment` VALUES (28, '17811223344', 6, '游乐区地面可以铺点软垫，防止孩子摔倒受伤。', '2026-01-06 15:20:00');
INSERT INTO `news_comment` VALUES (29, '16699887766', 6, '感谢物业为孩子们着想！', '2026-01-06 15:25:00');
INSERT INTO `news_comment` VALUES (30, '18977889900', 6, '希望能再增加一些适合低龄儿童的设施。', '2026-01-06 15:30:00');
INSERT INTO `news_comment` VALUES (31, '13812345670', 7, '供暖检查很有必要，去年我家暖气片不热，希望这次能排查出来。', '2026-01-04 10:10:00');
INSERT INTO `news_comment` VALUES (32, '18866778899', 7, '检查的时候能提前通知住户吗？方便在家配合。', '2026-01-04 10:15:00');
INSERT INTO `news_comment` VALUES (33, '19855667788', 7, '希望供暖温度能达标，去年有些天温度偏低。', '2026-01-04 10:20:00');
INSERT INTO `news_comment` VALUES (34, '15933445566', 7, '物业辛苦了，冬季供暖是大事，感谢你们的付出。', '2026-01-04 10:25:00');
INSERT INTO `news_comment` VALUES (35, '13644556677', 7, '检查结果能公示吗？让大家知道哪些问题已经解决。', '2026-01-04 10:30:00');
INSERT INTO `news_comment` VALUES (36, '13909876541', 8, '楼道终于干净了！之前堆积的杂物走路都不方便。', '2026-01-09 14:40:00');
INSERT INTO `news_comment` VALUES (37, '15822334455', 8, '有些住户不自觉，总往楼道堆东西，清理了还会再堆，建议加强管理。', '2026-01-09 14:45:00');
INSERT INTO `news_comment` VALUES (38, '17811223344', 8, '清理得很彻底，消除了消防隐患，点赞！', '2026-01-09 14:50:00');
INSERT INTO `news_comment` VALUES (39, '16699887766', 8, '希望能建立长效机制，定期清理楼道。', '2026-01-09 14:55:00');
INSERT INTO `news_comment` VALUES (40, '18977889900', 8, '我家楼道的旧家具也被清走了，太感谢了！', '2026-01-09 15:00:00');
INSERT INTO `news_comment` VALUES (41, '13812345670', 9, '植树活动我参加了，虽然累但很有意义，小区环境会越来越好。', '2026-01-12 09:10:00');
INSERT INTO `news_comment` VALUES (42, '18866778899', 9, '种的樱花树春天开花会很漂亮，期待！', '2026-01-12 09:15:00');
INSERT INTO `news_comment` VALUES (43, '19855667788', 9, '建议后续做好树木养护，确保成活率。', '2026-01-12 09:20:00');
INSERT INTO `news_comment` VALUES (44, '15933445566', 9, '可惜当天上班没参加，下次有这类活动一定报名。', '2026-01-12 09:25:00');
INSERT INTO `news_comment` VALUES (45, '13644556677', 9, '为小区绿化贡献一份力，人人有责！', '2026-01-12 09:30:00');
INSERT INTO `news_comment` VALUES (46, '13909876541', 10, '志愿服务队太好了！我也想加入，怎么报名？', '2026-01-05 16:10:00');
INSERT INTO `news_comment` VALUES (47, '15822334455', 10, '希望志愿服务队能帮助小区里的独居老人，做些力所能及的事。', '2026-01-05 16:15:00');
INSERT INTO `news_comment` VALUES (48, '17811223344', 10, '为热心业主点赞！共建和谐小区需要大家的努力。', '2026-01-05 16:20:00');
INSERT INTO `news_comment` VALUES (49, '16699887766', 10, '志愿服务队有哪些服务项目？能提前公示吗？', '2026-01-05 16:25:00');
INSERT INTO `news_comment` VALUES (50, '18977889900', 10, '我报名参加！希望能为小区做点贡献。', '2026-01-05 16:30:00');
INSERT INTO `news_comment` VALUES (52, '18507870000', 9, '🤩', '2026-01-12 15:53:59');
INSERT INTO `news_comment` VALUES (53, '13644556677', 9, 'hao', '2026-01-12 16:03:38');
INSERT INTO `news_comment` VALUES (54, '13644556677', 9, 'hao', '2026-01-12 16:03:45');
INSERT INTO `news_comment` VALUES (55, '13644556677', 9, '123', '2026-01-12 16:04:16');
INSERT INTO `news_comment` VALUES (56, '13644556677', 9, '321', '2026-01-12 16:10:48');
INSERT INTO `news_comment` VALUES (57, '18507870000', 9, 'nihao', '2026-01-12 16:14:09');
INSERT INTO `news_comment` VALUES (58, '18507870000', 9, '6666', '2026-01-12 16:20:48');
INSERT INTO `news_comment` VALUES (59, '13644556677', 9, '2222', '2026-01-12 16:21:33');

SET FOREIGN_KEY_CHECKS = 1;
