//
//  TaskListViewController.m
//  Priora
//
//  Created by Abdelrahman on 06/04/2026.
//
#import "TaskListViewController.h"
#import "TaskCell.h"
#import "AddTaskViewController.h"
#import "TaskStore.h"
#import "Task.h"
#import "TaskListConsumerDelegate.h"

@interface TaskListViewController () <UITableViewDelegate, UITableViewDataSource, TaskListConsumerDelegate, UISearchBarDelegate>
@property (weak, nonatomic) IBOutlet UISearchBar *searchBar;
@property (weak, nonatomic) IBOutlet UISegmentedControl *segmentControl;
@property (weak, nonatomic) IBOutlet UITableView *tasksTableView;
@property (strong, nonatomic) NSArray *tasks;
@property (strong, nonatomic) TaskStore *store;
@property (strong, nonatomic) NSDictionary<NSNumber *, NSArray *> *sectionedTasks;
@property (strong, nonatomic) NSArray<NSNumber *> *sectionPriorities;
@property (assign, nonatomic) BOOL isSectionedMode;
@end

@implementation TaskListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupNavigation];
    [self setupSearchAndSegment];
    [self setupTableView];
    _store = [TaskStore initStore];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshListDataWithReload:YES];
}

- (void)notifyChange {
    [self refreshListDataWithReload:YES];
}

- (void)refreshListDataWithReload:(BOOL)shouldReload {
    NSArray *allTasks = [self.store allTasks];
    NSInteger index = self.segmentControl.selectedSegmentIndex;
    NSString *searchText = self.searchBar.text;
    
    NSArray *workingArray = allTasks;
    if (index >= 1 && index <= 3) {
        TaskStatus targetStatus = (TaskStatus)(index - 1);
        NSPredicate *statusPredicate = [NSPredicate predicateWithFormat:@"status == %ld", (long)targetStatus];
        workingArray = [allTasks filteredArrayUsingPredicate:statusPredicate];
        self.isSectionedMode = NO;
    } else if (index == 4) {
        self.isSectionedMode = YES;
    } else {
        self.isSectionedMode = NO;
    }

    NSString *trimmedSearchText = [searchText stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];

    if (trimmedSearchText.length > 0) {
        NSPredicate *searchPredicate = [NSPredicate predicateWithFormat:@"title CONTAINS[cd] %@ OR taskDescription CONTAINS[cd] %@", trimmedSearchText, trimmedSearchText];
        workingArray = [workingArray filteredArrayUsingPredicate:searchPredicate];
    }

    if (self.isSectionedMode) {
        NSMutableDictionary *groups = [NSMutableDictionary new];
        for (Task *task in workingArray) {
            NSNumber *priorityKey = @(task.priority);
            NSMutableArray *group = groups[priorityKey] ?: [NSMutableArray new];
            [group addObject:task];
            groups[priorityKey] = group;
        }
        self.sectionedTasks = groups;
        self.sectionPriorities = [[groups allKeys] sortedArrayUsingSelector:@selector(compare:)];
        self.sectionPriorities = [[self.sectionPriorities reverseObjectEnumerator] allObjects]; // High to Low
    } else {
        self.tasks = workingArray;
    }

    if (shouldReload) {
        [self.tasksTableView reloadData];
    }
    [self updateEmptyState];
}

- (void)updateEmptyState {
    if (self.tasks.count == 0) {
        UILabel *noDataLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.tasksTableView.bounds.size.width, self.tasksTableView.bounds.size.height)];
        noDataLabel.text = @"No Tasks Yet\nTap + to get started!";
        noDataLabel.textColor = [UIColor secondaryLabelColor];
        noDataLabel.textAlignment = NSTextAlignmentCenter;
        noDataLabel.numberOfLines = 0;
        noDataLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
        self.tasksTableView.backgroundView = noDataLabel;
    } else {
        self.tasksTableView.backgroundView = nil;
    }
}

- (void)setupNavigation {
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"Priora";
    titleLabel.font = [UIFont boldSystemFontOfSize:32];
    titleLabel.textColor = [UIColor labelColor];
    [titleLabel sizeToFit];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:titleLabel];
    self.navigationItem.title = @"";
}

- (void)setupSearchAndSegment {
    self.searchBar.backgroundImage = [UIImage new];
    self.searchBar.searchTextField.backgroundColor = [UIColor systemGray6Color];
    self.searchBar.searchTextField.layer.cornerRadius = 12;
    self.searchBar.delegate = self;
    self.searchBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.segmentControl.translatesAutoresizingMaskIntoConstraints = NO;

    [NSLayoutConstraint activateConstraints:@[
        [self.searchBar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.searchBar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.searchBar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.searchBar.heightAnchor constraintEqualToConstant:60],
        [self.segmentControl.topAnchor constraintEqualToAnchor:self.searchBar.bottomAnchor constant:10],
        [self.segmentControl.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.segmentControl.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.segmentControl.heightAnchor constraintEqualToConstant:32]
    ]];

    [self.segmentControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor secondaryLabelColor]} forState:UIControlStateNormal];
    [self.segmentControl setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateSelected];
    self.segmentControl.selectedSegmentTintColor = [UIColor systemBlueColor];
    self.segmentControl.backgroundColor = [UIColor systemGray6Color];
    [self.segmentControl addTarget:self action:@selector(segmentChanged:) forControlEvents:UIControlEventValueChanged];
}

- (void)segmentChanged:(UISegmentedControl *)sender {
    [self refreshListDataWithReload:YES];
}

- (void)setupTableView {
    self.tasksTableView.dataSource = self;
    self.tasksTableView.delegate = self;
    self.tasksTableView.backgroundColor = [UIColor clearColor];
    self.tasksTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tasksTableView.rowHeight = UITableViewAutomaticDimension;
}

- (IBAction)addTaskAction:(id)sender {
    AddTaskViewController *vc = [self.storyboard instantiateViewControllerWithIdentifier:@"AddTaskViewController"];
    vc.delegate = self;
    vc.modalPresentationStyle = UIModalPresentationPageSheet;
    if (@available(iOS 15.0, *)) {
        UISheetPresentationController *sheet = vc.sheetPresentationController;
        if (sheet) {
            sheet.detents = @[[UISheetPresentationControllerDetent mediumDetent], [UISheetPresentationControllerDetent largeDetent]];
            sheet.prefersGrabberVisible = YES;
            sheet.preferredCornerRadius = 24.0;
        }
    }
    [self presentViewController:vc animated:YES completion:nil];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.isSectionedMode ? self.sectionPriorities.count : 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.isSectionedMode) {
        NSNumber *priority = self.sectionPriorities[section];
        return self.sectionedTasks[priority].count;
    }
    return self.tasks.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (!self.isSectionedMode) return nil;
    
    NSInteger priorityValue = [self.sectionPriorities[section] integerValue];
    switch (priorityValue) {
        case 0: return @"Low Priority";
        case 1: return @"Medium Priority";
        case 2: return @"High Priority";
        default: return @"Other";
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TaskCell *cell = [tableView dequeueReusableCellWithIdentifier:@"TaskCell" forIndexPath:indexPath];
    Task *task = [self taskForIndexPath:indexPath];
    [cell configureWithTask:task];
    return cell;
}

- (Task *)taskForIndexPath:(NSIndexPath *)indexPath {
    if (self.isSectionedMode) {
        NSNumber *priority = self.sectionPriorities[indexPath.section];
        return self.sectionedTasks[priority][indexPath.row];
    }
    return self.tasks[indexPath.row];
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    AddTaskViewController *vc = [self.storyboard instantiateViewControllerWithIdentifier:@"AddTaskViewController"];
    
    vc.currentTask = [self taskForIndexPath:indexPath];
    vc.delegate = self;
    
    vc.modalPresentationStyle = UIModalPresentationPageSheet;
    if (@available(iOS 15.0, *)) {
        UISheetPresentationController *sheet = vc.sheetPresentationController;
        if (sheet) {
            sheet.detents = @[[UISheetPresentationControllerDetent mediumDetent], [UISheetPresentationControllerDetent largeDetent]];
            sheet.prefersGrabberVisible = YES;
            sheet.preferredCornerRadius = 24.0;
        }
    }
    
    [self presentViewController:vc animated:YES completion:nil];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    UIContextualAction *deleteAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction *action, UIView *sourceView, void (^completionHandler)(BOOL)) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Delete Task" message:@"Are you sure?" preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) { completionHandler(NO); }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Delete" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
                Task *taskToDelete = [self taskForIndexPath:indexPath];
                [self.store removeTask:taskToDelete];
                [self refreshListDataWithReload:YES];
                completionHandler(YES);
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }];
    deleteAction.image = [UIImage systemImageNamed:@"trash"];
    return [UISwipeActionsConfiguration configurationWithActions:@[deleteAction]];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self refreshListDataWithReload:YES];
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {
    [searchBar resignFirstResponder];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    searchBar.text = @"";
    [searchBar resignFirstResponder];
    [self refreshListDataWithReload:YES];
}

@end
