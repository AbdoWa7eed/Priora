//
//  Task.h
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, TaskPriority) {
    TaskPriorityLow,
    TaskPriorityMedium,
    TaskPriorityHigh
};

typedef NS_ENUM(NSInteger, TaskStatus) {
    TaskStatusToDo,
    TaskStatusInProgress,
    TaskStatusDone
};

@interface Task : NSObject <NSSecureCoding>

@property (nonatomic, strong, readonly) NSString *taskID;
@property (nonatomic, strong) NSString *title;
@property (nonatomic, strong) NSString *taskDescription;
@property (nonatomic, assign) TaskPriority priority;
@property (nonatomic, assign) TaskStatus status;
@property (nonatomic, strong) NSDate *dueDate;
@property (nonatomic, assign) BOOL hasReminder;
@property (nonatomic, strong, readonly) NSDate *createdAt;

- (instancetype)initWithTitle:(NSString *)title
                  description:(NSString *)description
                   priority:(TaskPriority)priority
                      dueDate:(NSDate *) date;
- (NSString *)priorityString;
- (NSString *)statusString;
- (NSString *) dueDateString;

@end
